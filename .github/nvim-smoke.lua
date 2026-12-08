-- =========================================================================
-- =  CI용 Neovim 설정 스모크 테스트                                       =
-- =  실행: nvim --headless -c "luafile .github/nvim-smoke.lua"            =
-- =                                                                        =
-- =  주요 파일타입 샘플을 열어 ftplugin · LSP · 플러그인 설정을 실행시킨   =
-- =  뒤, :messages 에 에러가 남았는지 확인한다. 에러가 있으면 종료 코드 1. =
-- =========================================================================

local SAMPLE_EXTENSIONS = { "lua", "py", "kt", "java", "yaml", "md", "sh", "ts", "json" }
local SETTLE_MS = 5000 -- lazy 로딩 · LSP 시작 · 비동기 콜백이 끝날 때까지 대기

-- CI 에는 Mason 으로 LSP 를 설치하지 않으므로, 설치 중단 · 미설치 관련 메시지는 무시
local IGNORED_PATTERNS = {
  "^%[mason",
  "is not executable",
  "Spawning language server",
}

local ERROR_PATTERNS = { "E%d+:", "[Ee]rror", "stack traceback" }

local function matches_any(line, patterns)
  for _, pattern in ipairs(patterns) do
    if line:find(pattern) then return true end
  end
  return false
end

local function collect_errors()
  local errors = {}
  for line in vim.fn.execute("messages"):gmatch("[^\n]+") do
    if matches_any(line, ERROR_PATTERNS) and not matches_any(line, IGNORED_PATTERNS) then
      table.insert(errors, line)
    end
  end
  return errors
end

local sample_dir = vim.fn.tempname()
vim.fn.mkdir(sample_dir, "p")
for _, ext in ipairs(SAMPLE_EXTENSIONS) do
  local ok, err = pcall(vim.cmd.edit, vim.fs.joinpath(sample_dir, "sample." .. ext))
  if not ok then vim.api.nvim_echo({ { ("Error: sample.%s 열기 실패: %s"):format(ext, err) } }, true, {}) end
end

vim.defer_fn(function()
  local errors = collect_errors()
  if #errors > 0 then
    io.stderr:write("Neovim 설정 에러 " .. #errors .. "건:\n" .. table.concat(errors, "\n") .. "\n")
    vim.cmd("cquit 1")
    return
  end
  io.stdout:write(("OK: %d개 파일타입에서 에러 없음\n"):format(#SAMPLE_EXTENSIONS))
  vim.cmd("qall!")
end, SETTLE_MS)
