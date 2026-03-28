-- =========================================================================
-- =  nvim-tree 설정 (NERDTree 대체)                                      =
-- =========================================================================

return {
  "nvim-tree/nvim-tree.lua",
  version = "*",
  lazy = false, -- 바로 로딩되도록 설정
  dependencies = {
    "nvim-tree/nvim-web-devicons",
  },
  config = function()
    require("nvim-tree").setup({
      sort = {
        sorter = "case_sensitive",
      },
      view = {
        width = 30,
      },
      renderer = {
        group_empty = true,
        icons = {
           glyphs = {
              folder = {
                 arrow_closed = "",
                 arrow_open = "",
                 default = "",
                 open = "",
              },
           },
        },
      },
      filters = {
        dotfiles = false,
      },
    })

    -- NERDTree 에서 쓰던 <C-t> 토글 기능 (Tagbar와 함께 토글)
    vim.keymap.set("n", "<C-t>", function()
      vim.cmd("NvimTreeToggle")
      -- Tagbar가 설치되어 있을 때만 실행하도록 예외 처리 (설치 전일 수 있으므로)
      pcall(vim.cmd, "TagbarToggle .")
    end, { silent = true, desc = "Toggle NvimTree & Tagbar" })

    -- NERDTreeFocus 와 유사한 기능 (<C-w>t)
    vim.keymap.set("n", "<C-w>t", ":NvimTreeFocus<CR>", { silent = true })
  end,
}
