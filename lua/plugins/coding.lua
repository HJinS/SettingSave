-- =========================================================================
-- =  코딩 관련 설정 (COC, Formatting, Commenting, etc.)                   =
-- =========================================================================

return {
  -- Conquer of Completion (COC)
  {
    "neoclide/coc.nvim",
    branch = "release",
    lazy = false,
    priority = 100,
    config = function()
      -- 글로벌 익스텐션 목록 (자동 설치)
      vim.g.coc_global_extensions = {
        "coc-java",
        "coc-java-debug",
        "coc-json",
        "coc-pyright",
        "coc-kotlin",
        "coc-tsserver",
        "coc-yaml",
        "coc-html",
        "coc-css",
        "coc-git",
        "coc-snippets"
      }

      -- 단축키 설정
      local keyset = vim.keymap.set
      local opts = { silent = true, buffer = false }

      -- LSP 탐색 (COC 표준 방식)
      keyset("n", "gd", "<Plug>(coc-definition)", { desc = "Go to Definition" })
      keyset("n", "gy", "<Plug>(coc-type-definition)", { desc = "Go to Type Definition" })
      keyset("n", "gi", "<Plug>(coc-implementation)", { desc = "Go to Implementation" })
      keyset("n", "gr", "<Plug>(coc-references)", { desc = "Go to References" })

      -- 문서 확인 (K)
      function _G.show_docs()
        local cw = vim.fn.expand('<cword>')
        if vim.fn.index({'vim', 'help'}, vim.bo.filetype) >= 0 then
          vim.api.nvim_command('h ' .. cw)
        elseif vim.api.nvim_eval('coc#rpc#ready()') then
          vim.fn.CocActionAsync('doHover')
        else
          vim.api.nvim_command('!' .. vim.o.keywordprg .. ' ' .. cw)
        end
      end
      keyset("n", "K", "<CMD>lua _G.show_docs()<CR>", { silent = true, desc = "Show Documentation" })

      -- 심볼 이름 변경 및 퀵픽스
      keyset("n", "<leader>rn", "<Plug>(coc-rename)", { silent = true, desc = "Rename" })
      keyset("n", "<leader>qf", "<Plug>(coc-fix-current)", { silent = true, desc = "Quickfix" })

      -- 코드 액션 및 임포트 정리
      keyset("n", "<leader>ca", "<Plug>(coc-codeaction-cursor)", { silent = true, desc = "Code Action (Cursor)" })
      keyset("n", "<leader>co", ":call CocAction('organizeImport')<CR>", { silent = true, desc = "Organize Imports" })

      -- 자동완성 TAB 설정
      function _G.check_back_space()
        local col = vim.fn.col('.') - 1
        return col == 0 or vim.fn.getline('.'):sub(col, col):match('%s') ~= nil
      end

      local opts_expr = { silent = true, noremap = true, expr = true, replace_keycodes = false }
      keyset("i", "<TAB>", 'coc#pum#visible() ? coc#pum#next(1) : v:lua.check_back_space() ? "<TAB>" : coc#refresh()', opts_expr)
      keyset("i", "<S-TAB>", 'coc#pum#visible() ? coc#pum#prev(1) : "<C-h>"', opts_expr)

      -- Enter 매핑: Vimscript 함수를 직접 사용하여 충돌 방지
      vim.cmd([[
        inoremap <silent><expr> <cr> coc#pum#visible() ? coc#pum#confirm() : "\<C-g>u\<CR>\<c-r>=coc#on_enter()\<CR>"
      ]])
    end,
  },

  -- Avante.nvim (Cursor-like AI Experience)
  {
    "yetone/avante.nvim",
    event = "VeryLazy",
    lazy = false,
    version = false, -- 최신 기능 사용을 위해 마스터 브랜치 권장
    opts = {
      provider = "openai", -- 기본적으로 openai 구조를 따르는 다른 모델 사용 가능
      auto_suggestions_provider = "openai",
    },
    build = "make",
    dependencies = {
      "stevearc/dressing.nvim",
      "nvim-lua/plenary.nvim",
      "MunifTanjim/nui.nvim",
      "hrsh7th/nvim-cmp",
      "nvim-tree/nvim-web-devicons",
      "zbirenbaum/copilot.lua",
      {
        "HakonHarnes/img-clip.nvim",
        event = "VeryLazy",
        opts = {
          default = {
            embed_image_as_base64 = false,
            prompt_for_file_name = false,
            drag_and_drop = { insert_mode = true },
            use_absolute_path = true,
          },
        },
      },
      {
        "MeanderingProgrammer/render-markdown.nvim",
        opts = { file_types = { "markdown", "Avante" } },
        ft = { "markdown", "Avante" },
      },
    },
    keys = {
      { "<leader>aa", function() require("avante.api").ask() end, desc = "Avante Ask", mode = { "n", "v" } },
      { "<leader>ar", function() require("avante.api").refresh() end, desc = "Avante Refresh" },
      { "<leader>ae", function() require("avante.api").edit() end, desc = "Avante Edit", mode = "v" },
    },
  },

  -- DAP (디버깅 도구)
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      "rcarriga/nvim-dap-ui",
      "nvim-neotest/nvim-nio",
    },
    config = function()
      local dap, dapui = require("dap"), require("dapui")
      dapui.setup()
      dap.listeners.after.event_initialized["dapui_config"] = function() dapui.open() end
      dap.listeners.before.event_terminated["dapui_config"] = function() dapui.close() end
      dap.listeners.before.event_exited["dapui_config"] = function() dapui.close() end
    end,
  },

  -- Mason (LSP/DAP 관리자)
  {
    "williamboman/mason.nvim",
    cmd = "Mason",
    build = ":MasonUpdate",
    opts = {
      ensure_installed = {
        "java-debug-adapter",
        "java-test",
      },
    },
    config = function(_, opts)
      require("mason").setup(opts)
      local mr = require("mason-registry")
      local function ensure_installed()
        for _, tool in ipairs(opts.ensure_installed or {}) do
          local p = mr.get_package(tool)
          if p and not p:is_installed() then p:install() end
        end
      end
      if mr.refresh then mr.refresh(ensure_installed) else ensure_installed() end
    end,
  },

  -- Comment.nvim (주석 도구)
  { "numToStr/Comment.nvim", opts = {}, lazy = false },

  -- Autopairs (괄호 자동 닫기)
  { 
    "windwp/nvim-autopairs", 
    event = "InsertEnter", 
    config = function()
      require("nvim-autopairs").setup({
        check_ts = true,
        disable_filetype = { "TelescopePrompt" },
        -- nvim-autopairs가 Enter를 가로채지 않도록 강제 (coc가 처리하게 함)
        map_cr = false, 
      })
    end
  },

  -- Refactoring.nvim (코드 리팩토링 자동화)
  {
    "ThePrimeagen/refactoring.nvim",
    dependencies = { "nvim-lua/plenary.nvim", "nvim-treesitter/nvim-treesitter" },
    config = function() require("refactoring").setup() end,
    keys = {
      { "<leader>re", function() require('refactoring').refactor('Extract Function') end, mode = "x", desc = "Extract Function" },
      { "<leader>rv", function() require('refactoring').refactor('Extract Variable') end, mode = "x", desc = "Extract Variable" },
      { "<leader>ri", function() require('refactoring').refactor('Inline Variable') end, mode = { "n", "x" }, desc = "Inline Variable" },
    },
  },

  -- AI Assistant (CodeCompanion - gemini-cli 직접 연동)
  {
    "olimorris/codecompanion.nvim",
    dependencies = { "nvim-lua/plenary.nvim", "nvim-treesitter/nvim-treesitter" },
    opts = {
      strategies = { chat = { adapter = "gemini_cli" }, inline = { adapter = "gemini_cli" } },
      adapters = {
        gemini_cli = function()
          return require("codecompanion.adapters").extend("openai", {
            name = "gemini-cli",
            handler = function(self, payload)
              local prompt = payload.messages[#payload.messages].content
              local handle = io.popen("gemini-cli " .. string.format("%q", prompt))
              local result = handle:read("*a")
              handle:close()
              return { status = 200, body = { choices = { { message = { content = result } } } } }
            end,
            opts = { stream = false },
          })
        end,
      },
    },
    keys = {
      { "<leader>a", "<cmd>CodeCompanionChat Toggle<cr>", desc = "AI Chat Toggle" },
      { "<leader>ca", "<cmd>CodeCompanionActions<cr>", mode = { "n", "v" }, desc = "AI Actions" },
    },
  },

  -- Which-Key 그룹 추가
  {
    "folke/which-key.nvim",
    opts = {
      spec = {
        { "<leader>t", group = "test" },
        { "<leader>c", group = "code/ai", mode = { "n", "v" } },
        { "<leader>a", group = "avante", mode = { "n", "v" } },
        { "<leader>b", group = "buffer" },
        { "<leader>l", group = "lsp/coc" },
        { "<leader>m", group = "multi-cursor/treesj" },
        { "<leader>r", group = "refactor", mode = { "n", "x" } },
        { "<leader>d", group = "debug" },
        { "<leader>g", group = "git" },
        { "<leader>gc", group = "conflict" },
        { "<leader>s", group = "search" },
        { "<leader>x", group = "trouble" },
      },
    },
  },

  -- Nvim-Surround
  { "kylechui/nvim-surround", version = "*", event = "VeryLazy", config = function() require("nvim-surround").setup({}) end },

  -- Conform (포매팅)
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    opts = {
      formatters_by_ft = {
        lua = { "stylua" },
        javascript = { "prettierd" },
        typescript = { "prettierd" },
        json = { "prettierd" },
        html = { "prettierd" },
        css = { "prettierd" },
        markdown = { "prettierd" },
        mdx = { "prettierd" },
      },
      format_on_save = { timeout_ms = 500, lsp_fallback = true },
    },
  },
}
