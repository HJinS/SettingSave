return {
  "nvim-tree/nvim-tree.lua",
  version = "*",
  lazy = false,
  dependencies = { "nvim-tree/nvim-web-devicons" },
  config = function()
    require("nvim-tree").setup({
      -- 1. 버퍼 누수 방지: 항상 기존 버퍼를 재사용하고, 창을 닫을 때 버퍼를 정리
      reload_on_bufenter = true,
      view = {
        width = 30,
        side = "left",
      },
      actions = {
        open_file = {
          quit_on_open = false, -- 파일을 열어도 트리를 닫지 않음 (원하면 true로 변경 가능)
        },
      },
      -- 현재 열려 있는 파일 위치를 자동으로 추적
      update_focused_file = {
        enable = true,
        update_root = false,
      },
    })

    -- 2. [가장 중요] 마지막 창이 NvimTree면 Neovim 종료
    -- 복잡한 조건 없이, 현재 창이 하나인데 그게 트리라면 무조건 끈다.
    vim.api.nvim_create_autocmd("BufEnter", {
      group = vim.api.nvim_create_augroup("NvimTreeAutoClose", { clear = true }),
      callback = function()
        local wins = vim.api.nvim_list_wins()
        if #wins == 1 and vim.bo[vim.api.nvim_win_get_buf(wins[1])].filetype == "NvimTree" then
          vim.cmd("quit")
        end
      end
    })

    -- 3. 단축키 설정
    -- Toggle 대신, 열려있으면 닫고 닫혀있으면 여는 확실한 명령어 사용
    vim.keymap.set("n", "<C-t>", ":NvimTreeToggle<CR>", { silent = true })
    vim.keymap.set("n", "<C-w>t", ":NvimTreeFocus<CR>", { silent = true })
    vim.keymap.set("n", "<C-s>", ":AerialToggle!<CR>", { silent = true })
  end,
}
