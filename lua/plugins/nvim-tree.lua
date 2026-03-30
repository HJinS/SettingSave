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
      update_focused_file = {
        enable = true,
        update_root = false,
      },
    })

    -- NERDTree 에서 쓰던 <C-t> 토글 기능 (Aerial과 함께 토글)
    vim.keymap.set("n", "<C-t>", function()
      vim.cmd("NvimTreeToggle")
      -- Aerial이 설치되어 있을 때만 실행하도록 예외 처리
      pcall(vim.cmd, "AerialToggle!")
    end, { silent = true, desc = "Toggle NvimTree & Aerial" })

    -- NERDTreeFocus 와 유사한 기능 (<C-w>t)
    vim.keymap.set("n", "<C-w>t", ":NvimTreeFocus<CR>", { silent = true })
  end,
}
