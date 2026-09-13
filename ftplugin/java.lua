-- =========================================================================
-- =  Java 파일 설정                                                      =
-- =========================================================================
-- gd, gy, gi, gr, K, <leader>rn, <leader>ca, <leader>co, [d, ]d 는
-- coding.lua의 LspAttach에서 전역으로 설정됨

local function map(mode, lhs, rhs, desc)
  vim.keymap.set(mode, lhs, rhs, { buffer = true, silent = true, desc = desc })
end

vim.bo.expandtab = true
vim.bo.shiftwidth = 4
vim.bo.tabstop = 4
vim.bo.softtabstop = 4
