return {
  "nvim-tree/nvim-tree.lua",
  version = "*",
  lazy = false,
  dependencies = { "nvim-tree/nvim-web-devicons" },
  config = function()
    local api = require("nvim-tree.api")

    require("nvim-tree").setup({
      on_attach = function(bufnr)
        api.config.mappings.default_on_attach(bufnr)
        -- 버퍼가 목록에 남지 않도록 설정
        vim.api.nvim_buf_set_option(bufnr, "buflisted", false)
        vim.api.nvim_buf_set_option(bufnr, "bufhidden", "wipe")
      end,
      sync_root_with_cwd = true,
      respect_buf_cwd = true,
      view = {
        width = 30,
        side = "left",
      },
      actions = {
        open_file = {
          quit_on_open = false,
        },
      },
    })

    -- [핵심] 스택 방지용 커스텀 토글 함수
    local function smart_tree_toggle()
      if api.tree.is_visible() then
        api.tree.close()
        -- 닫은 후 혹시 남아있을지 모르는 NvimTree 타입의 모든 버퍼 삭제
        vim.schedule(function()
          for _, buf in ipairs(vim.api.nvim_list_bufs()) do
            if vim.api.nvim_buf_get_option(buf, "filetype") == "NvimTree" then
              vim.cmd("silent! bwipeout " .. buf)
            end
          end
        end)
      else
        api.tree.open()
        vim.cmd("wincmd p")
      end
    end

    -- [핵심] 종료 시 트리 무시 로직
    vim.api.nvim_create_autocmd("BufEnter", {
      group = vim.api.nvim_create_augroup("NvimTreeClose", { clear = true }),
      callback = function()
        local wins = vim.api.nvim_list_wins()
        if #wins == 1 then
          local buf = vim.api.nvim_win_get_buf(wins[1])
          if vim.api.nvim_buf_get_option(buf, "filetype") == "NvimTree" then
            vim.cmd("silent! qa")
          end
        end
      end,
    })

    -- 단축키 매핑 (커스텀 함수 사용)
    vim.keymap.set("n", "<C-t>", smart_tree_toggle, { silent = true, desc = "Smart NvimTree Toggle" })
  end,
}
