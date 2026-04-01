return {
  "nvim-tree/nvim-tree.lua",
  version = "*",
  lazy = false,
  dependencies = { "nvim-tree/nvim-web-devicons" },
  config = function()
    require("nvim-tree").setup({
      sync_root_with_cwd = false, -- 루트 고정 (스택 방지)
      respect_buf_cwd = false,
      update_focused_file = {
        enable = true,
        update_root = false, -- 포커스는 하되 루트는 바꾸지 않음
      },
      view = {
        width = 30,
        side = "left",
      },
      renderer = {
        group_empty = true,
        highlight_opened_files = "all",
      },
      -- 세션 복원 시 트리가 꼬이는 것을 방지하기 위해 
      -- nvim-tree가 이미 열려 있으면 다시 열지 않도록 설정
    })

    -- [해결] 마지막 창이 nvim-tree일 때 자동으로 Neovim 종료
    vim.api.nvim_create_autocmd("BufEnter", {
      group = vim.api.nvim_create_augroup("NvimTreeClose", { clear = true }),
      pattern = "*",
      callback = function()
        local layout = vim.api.nvim_call_function("winlayout", {})
        if layout[1] == "leaf" and vim.api.nvim_buf_get_option(vim.api.nvim_win_get_buf(layout[2]), "filetype") == "NvimTree" and layout[3] == nil then
          vim.cmd("confirm quit")
        end
      end,
    })

    -- 단축키
    vim.keymap.set("n", "<C-t>", ":NvimTreeToggle<CR>", { silent = true })
  end,
}
