-- =========================================================================
-- =  코딩 관련 설정 (COC, Formatting, Commenting, etc.)                   =
-- =========================================================================

return {
  -- Conquer of Completion (COC)
  {
    "neoclide/coc.nvim",
    branch = "release",
    config = function()
      -- 단축키 설정
      local keyset = vim.keymap.set
      
      -- GoTo 코드 이동
      keyset("n", "gd", "<Plug>(coc-definition)", { silent = true, noremap = false })
      keyset("n", "gy", "<Plug>(coc-type-definition)", { silent = true, noremap = false })
      keyset("n", "gi", "<Plug>(coc-implementation)", { silent = true, noremap = false })
      keyset("n", "gr", "<Plug>(coc-references)", { silent = true, noremap = false })

      -- 문서 확인 (K)
      _G.show_docs = function()
        local filetype = vim.bo.filetype
        if vim.fn.index({ "vim", "help" }, filetype) >= 0 then
          vim.api.nvim_command("h " .. vim.fn.expand("<cword>"))
        elseif vim.fn["coc#rpc#ready"]() == 1 then
          vim.fn.CocActionAsync("doHover")
        else
          vim.api.nvim_feedkeys("K", "in", false)
        end
      end
      keyset("n", "K", "<CMD>lua _G.show_docs()<CR>", { silent = true })

      -- 심볼 이름 변경 (Rename)
      keyset("n", "<leader>rn", "<Plug>(coc-rename)", { silent = true })

      -- 퀵픽스 (Quickfix)
      keyset("n", "<leader>qf", "<Plug>(coc-fix-current)", { silent = true })

      -- TAB 자동완성
      _G.check_back_space = function()
        local col = vim.fn.col(".") - 1
        return col == 0 or vim.fn.getline("."):sub(col, col):match("%s") ~= nil
      end

      local opts_expr = { silent = true, noremap = true, expr = true, replace_keycodes = false }
      keyset("i", "<TAB>", 'coc#pum#visible() ? coc#pum#next(1) : v:lua.check_back_space() ? "<TAB>" : coc#refresh()', opts_expr)
      keyset("i", "<S-TAB>", 'coc#pum#visible() ? coc#pum#prev(1) : "<C-h>"', opts_expr)
      keyset("i", "<CR>", 'coc#pum#visible() ? coc#pum#confirm() : "<C-g>u<CR><c-r>=coc#on_enter()<CR>"', opts_expr)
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
      
      -- 저장소 정보가 없을 경우를 대비해 새로고침 후 설치 진행
      local function ensure_installed()
        for _, tool in ipairs(opts.ensure_installed or {}) do
          local p = mr.get_package(tool)
          if p and not p:is_installed() then
            p:install()
          end
        end
      end

      if mr.refresh then
        mr.refresh(ensure_installed)
      else
        ensure_installed()
      end
    end,
  },

  -- Comment.nvim (주석 도구)
  {
    "numToStr/Comment.nvim",
    opts = {},
    lazy = false,
  },

  -- Autopairs (괄호 자동 닫기)
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    opts = {},
  },

  -- Refactoring.nvim (코드 리팩토링 자동화)
  {
    "ThePrimeagen/refactoring.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
    },
    config = function()
      require("refactoring").setup()
    end,
    keys = {
      { "<leader>re", function() require('refactoring').refactor('Extract Function') end, mode = "x", desc = "Extract Function" },
      { "<leader>rf", function() require('refactoring').refactor('Extract Function To File') end, mode = "x", desc = "Extract Function To File" },
      { "<leader>rv", function() require('refactoring').refactor('Extract Variable') end, mode = "x", desc = "Extract Variable" },
      { "<leader>ri", function() require('refactoring').refactor('Inline Variable') end, mode = { "n", "x" }, desc = "Inline Variable" },
      { "<leader>rb", function() require('refactoring').refactor('Extract Block') end, desc = "Extract Block" },
      { "<leader>rbf", function() require('refactoring').refactor('Extract Block To File') end, desc = "Extract Block To File" },
    },
  },

  -- Which-Key 그룹 추가를 위한 추가 선언
  {
    "folke/which-key.nvim",
    opts = {
      spec = {
        { "<leader>r", group = "refactor", mode = { "n", "x" } },
      },
    },
  },

  -- AI Assistant (CodeCompanion - gemini-cli 직접 연동)
  {
    "olimorris/codecompanion.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
    },
    opts = {
      strategies = {
        chat = { adapter = "gemini_cli" },
        inline = { adapter = "gemini_cli" },
      },
      adapters = {
        gemini_cli = function()
          return require("codecompanion.adapters").extend("openai", { -- 구조를 위해 openai 베이스 사용
            name = "gemini-cli",
            url = "", -- URL은 사용하지 않음
            handler = function(self, payload)
              -- 실제 터미널의 gemini-cli 명령어를 실행하여 결과를 가져오는 커스텀 핸들러
              local prompt = payload.messages[#payload.messages].content
              -- gemini-cli [프롬프트] 형태로 호출 (stdout 결과만 추출)
              local handle = io.popen("gemini-cli " .. string.format("%q", prompt))
              local result = handle:read("*a")
              handle:close()
              
              -- 결과를 CodeCompanion 형식으로 반환
              return {
                status = 200,
                body = {
                  choices = {
                    { message = { content = result } }
                  }
                }
              }
            end,
            -- 스트리밍은 CLI 특성상 지원이 어려울 수 있으므로 비활성화
            opts = { stream = false },
          })
        end,
      },
    },
    keys = {
      { "<leader>a", "<cmd>CodeCompanionChat Toggle<cr>", desc = "AI Chat Toggle" },
      { "<leader>ca", "<cmd>CodeCompanionActions<cr>", mode = { "n", "v" }, desc = "AI Actions" },
      { "ga", "<cmd>CodeCompanionChat Add<cr>", mode = "v", desc = "Add Visual Selection to AI Chat" },
    },
  },

  -- Neotest (전문적인 테스트 환경)
  {
    "nvim-neotest/neotest",
    dependencies = {
      "nvim-neotest/nvim-nio",
      "nvim-lua/plenary.nvim",
      "antoinemadec/FixCursorHold.nvim",
      "nvim-treesitter/nvim-treesitter",
      "nvim-neotest/neotest-python",
      "haydenmeade/neotest-jest",
      "rcasia/neotest-java",
      "mfussenegger/nvim-jdtls",
      "mfussenegger/nvim-dap",
      "rcarriga/nvim-dap-ui", -- 디버그 UI 추가
    },
    opts = function()
      return {
        discovery = {
          enabled = true,
          root = require("neotest.lib").files.match_root_pattern(".git", "build.gradle", "settings.gradle", "pom.xml"),
        },
        output = {
          open_on_run = true, -- 테스트 실행 시 결과 팝업을 일단 띄움
          enter = false,
        },
        output_panel = {
          enabled = true,
          open_on_run = true, -- 하단 패널에도 실시간 로그 출력
        },
        floating = {
          border = "rounded",
          max_height = 0.8,
          max_width = 0.9,
        },
        summary = {
          mappings = {
            expand = { "<CR>", "+" },
            expand_all = "e",
            output = "o",
            short = "i",
            run = "r",
            debug = "d",
          },
        },
      }
    end,
    config = function(_, opts)
      -- 어댑터 명시적 로드
      opts.adapters = {
        require("neotest-python")({ dapsrv = true }),
        require("neotest-jest")({
          jestCommand = "npm test --",
          env = { CI = true },
          cwd = function() return vim.fn.getcwd() end,
        }),
        require("neotest-java")({
          ignore_wrapper = false,
          jdtls_wait_timeout = 30000,
          incremental_build = true,
          -- args를 제거하여 기본 동작 확인 (필요시 나중에 추가)
        }),
      }

      -- Neotest 설정 실행
      require("neotest").setup(opts)

      -- Neotest 전용 진단 설정 (가상 텍스트로 에러 메시지 표시)
      local neotest_ns = vim.api.nvim_create_namespace("neotest")
      vim.diagnostic.config({
        virtual_text = {
          format = function(diagnostic)
            return diagnostic.message:gsub("\n", " "):gsub("\t", " "):gsub("%s+", " ")
          end,
        },
      }, neotest_ns)

      -- DAP UI 자동화 설정
      local dap, dapui = require("dap"), require("dapui")
      dapui.setup()
      dap.listeners.after.event_initialized["dapui_config"] = function() dapui.open() end
      dap.listeners.before.event_terminated["dapui_config"] = function() dapui.close() end
      dap.listeners.before.event_exited["dapui_config"] = function() dapui.close() end
    end,
    keys = {
      { "<leader>tr", function() require("neotest").run.run() end, desc = "Run Nearest Test" },
      { "<leader>tf", function() require("neotest").run.run(vim.fn.expand("%")) end, desc = "Run File Tests" },
      { "<leader>td", function() require("neotest").run.run({ strategy = "dap" }) end, desc = "Debug Nearest Test" },
      { "<leader>ts", function() require("neotest").summary.toggle() end, desc = "Toggle Test Summary" },
      { "<leader>to", function() require("neotest").output.open({ enter = true, border = "rounded" }) end, desc = "Show Floating Output" },
      { "<leader>tp", function() require("neotest").output_panel.toggle() end, desc = "Toggle Output Panel" },
    },
  },

  -- Which-Key 그룹 추가
  {
    "folke/which-key.nvim",
    opts = {
      spec = {
        { "<leader>t", group = "test" },
        { "<leader>c", group = "code/ai", mode = { "n", "v" } },
        { "<leader>r", group = "refactor", mode = { "n", "x" } },
        { "<leader>d", group = "debug" },
      },
    },
  },

  -- Nvim-Surround (괄호, 따옴표 등 감싸기 도구)
  {
    "kylechui/nvim-surround",
    version = "*",
    event = "VeryLazy",
    config = function()
        require("nvim-surround").setup({})
    end
  },

  -- Conform (최신 포매팅 도구)
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    opts = {
      formatters_by_ft = {
        lua = { "stylua" },
        javascript = { "prettierd", "prettier", stop_after_first = true },
        typescript = { "prettierd", "prettier", stop_after_first = true },
        javascriptreact = { "prettierd", "prettier", stop_after_first = true },
        typescriptreact = { "prettierd", "prettier", stop_after_first = true },
        json = { "prettierd", "prettier", stop_after_first = true },
        html = { "prettierd", "prettier", stop_after_first = true },
        css = { "prettierd", "prettier", stop_after_first = true },
        markdown = { "prettierd", "prettier", stop_after_first = true },
      },
      format_on_save = { timeout_ms = 500, lsp_fallback = true },
    },
  },
}
