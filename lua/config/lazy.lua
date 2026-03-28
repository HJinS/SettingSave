-- =========================================================================
-- =  Lazy.nvim 부트스트랩                                               =
-- =========================================================================

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", -- latest stable release
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- 플러그인 설정 및 로드
require("lazy").setup({
  spec = {
    -- lua/plugins 폴더의 모든 파일을 로드합니다.
    { import = "plugins" },
  },
  install = { colorscheme = { "catppuccin" } },
  checker = { enabled = true }, -- 자동으로 업데이트 체크
})
