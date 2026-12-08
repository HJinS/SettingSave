-- 프로젝트 설정 파일을 보고 conform(<leader>f / 저장 시)이 쓸 포매터를 고른다.
--   Python: ruff 설정 → ruff / black·isort 설정 → black·isort / 없으면 ruff
--   Kotlin: ktfmt 사용 → ktfmt / ktlint 사용 → ktlint / 없으면 kotlin-lsp(LSP 포맷)
-- 실행 파일은 프로젝트 .venv 안의 것을 우선 사용 (프로젝트가 고정한 버전과 맞추기 위해)
local M = {}

local HOME = vim.uv.os_homedir()
local RUFF = { "ruff_fix", "ruff_format" }

local function buf_dir(bufnr)
  return vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr))
end

-- 버퍼 위치부터 위로 올라가며 찾은 파일 경로들 (가까운 순)
local function find_up(bufnr, names)
  return vim.fs.find(names, { upward = true, path = buf_dir(bufnr), stop = HOME, limit = math.huge })
end

local function read(path)
  local f = path and io.open(path, "r")
  if not f then return "" end
  local text = f:read("*a")
  f:close()
  return text
end

-- 위로 찾은 파일들 중 하나라도 pattern을 포함하는지
local function any_contains(paths, pattern)
  return vim.iter(paths):any(function(p) return read(p):find(pattern) ~= nil end)
end

-- .venv/bin/<bin> 이 있으면 그 경로, 없으면 <bin> (PATH/Mason)
local function resolve(bin, dir)
  local venv = vim.fs.find(".venv", { upward = true, type = "directory", path = dir, stop = HOME })[1]
  local exe = venv and (venv .. "/bin/" .. bin)
  return (exe and vim.fn.executable(exe) == 1) and exe or bin
end

-- 프로젝트가 쓰는 도구가 설치돼 있지 않으면 conform이 조용히 LSP 포맷으로 넘어가므로 버퍼당 한 번 알림
local function warn_missing(bufnr, bins)
  local missing = vim.tbl_filter(function(b) return vim.fn.executable(resolve(b, buf_dir(bufnr))) == 0 end, bins)
  if #missing == 0 or vim.b[bufnr].format_detect_warned then return end
  vim.b[bufnr].format_detect_warned = true
  vim.notify(("프로젝트 포매터 %s 미설치 → LSP 포맷으로 대체 (예: uv add --dev %s)")
    :format(table.concat(missing, ", "), table.concat(missing, " ")), vim.log.levels.WARN)
end

function M.python(bufnr)
  local pyproject = find_up(bufnr, { "pyproject.toml" })
  if #find_up(bufnr, { "ruff.toml", ".ruff.toml" }) > 0 or any_contains(pyproject, "%[tool%.ruff") then
    return RUFF
  end
  local uses_isort = any_contains(pyproject, "%[tool%.isort%]")
    or #find_up(bufnr, { ".isort.cfg" }) > 0
    or any_contains(find_up(bufnr, { "setup.cfg", "tox.ini" }), "%[isort%]")
  local uses_black = any_contains(pyproject, "%[tool%.black%]")
  local selected = vim.list_extend(uses_isort and { "isort" } or {}, uses_black and { "black" } or {})
  if #selected == 0 then return RUFF end
  warn_missing(bufnr, selected)
  return selected
end

function M.kotlin(bufnr)
  -- 멀티 모듈이면 플러그인 설정이 루트 build 파일에 있으므로 위쪽 build 파일 전부 확인
  local build_files = find_up(bufnr, { "build.gradle.kts", "build.gradle", "pom.xml" })
  if any_contains(build_files, "ktfmt") then return { "ktfmt" } end
  if any_contains(build_files, "ktlint") or any_contains(find_up(bufnr, { ".editorconfig" }), "ktlint_") then
    return { "ktlint" }
  end
  return {} -- 빈 목록 → lsp_format = "fallback"으로 kotlin-lsp 포맷
end

-- conform formatter의 command: 프로젝트 .venv 안의 실행 파일 우선
function M.venv_command(bin)
  return function(_, ctx) return resolve(bin, ctx.dirname) end
end

return M
