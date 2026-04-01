-- =========================================================================
-- =  Java 파일 설정 (coc-java 기반 - 강제 모드)                           =
-- =========================================================================

-- 단축키 매핑 함수 (buffer-local)
local function map(mode, lhs, rhs, desc)
  vim.keymap.set(mode, lhs, rhs, { buffer = true, silent = true, desc = desc })
end

-- [테스트 디버깅] (테스트 실행은 전역 단축키 <leader>tr, <leader>tf 사용)
map("n", "<leader>td", ":CocCommand java.test.debug<CR>", "Debug Nearest Test")

-- [정리] Organize Imports
map("n", "<leader>co", ":CocCommand java.action.organizeImports<CR>", "Organize Imports")

-- 포맷팅 및 들여쓰기
vim.bo.expandtab = true
vim.bo.shiftwidth = 4
vim.bo.tabstop = 4
vim.bo.softtabstop = 4

-- [강제 트리거] Java 파일을 열었을 때 COC가 인덱싱을 시작하지 않는다면 
-- 수동으로 서버 활성화를 시도할 수 있도록 설정
vim.defer_fn(function()
  if vim.fn["coc#rpc#ready"]() == 1 then
    -- 필요시 초기화 명령 실행
  end
end, 500)
