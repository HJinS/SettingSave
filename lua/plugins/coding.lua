-- =========================================================================
-- =  코딩 관련 설정 (Native LSP + blink.cmp + Formatting 등)            =
-- =========================================================================

return {
  -- ── Native LSP ──────────────────────────────────────────────────────
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "williamboman/mason.nvim",
      "williamboman/mason-lspconfig.nvim",
    },
    config = function()
      -- 진단 표시
      vim.diagnostic.config({
        virtual_text = true,
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = "✖",
            [vim.diagnostic.severity.WARN]  = "⚠",
            [vim.diagnostic.severity.INFO]  = "ℹ",
            [vim.diagnostic.severity.HINT]  = "➤",
          },
        },
        underline = true,
        update_in_insert = false,
        float = { border = "rounded", source = true },
      })

      -- LSP가 연결된 버퍼에만 적용되는 단축키
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("LspKeymaps", { clear = true }),
        callback = function(ev)
          local map = function(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = ev.buf, silent = true, desc = desc })
          end
          local fzf = require("fzf-lua")
          map("n", "gd", function() fzf.lsp_definitions({ jump_to_single_result = true }) end,      "Go to Definition")
          map("n", "gy", function() fzf.lsp_typedefs({ jump_to_single_result = true }) end,         "Go to Type Definition")
          map("n", "gi", function() fzf.lsp_implementations({ jump_to_single_result = true }) end,  "Go to Implementation")
          map("n", "gr", function() fzf.lsp_references() end,                                       "Go to References")
          map("n", "K",          vim.lsp.buf.hover,          "Show Documentation")
          map("n", "<leader>rn", vim.lsp.buf.rename,         "Rename")
          map("n", "<leader>ca", vim.lsp.buf.code_action,    "Code Action")
          map("n", "<leader>qf", function()
            vim.lsp.buf.code_action({ apply = true, context = { only = { "quickfix" }, diagnostics = {} } })
          end, "Quick Fix")
          map("n", "<leader>co", function()
            vim.lsp.buf.code_action({ apply = true, context = { only = { "source.organizeImports" }, diagnostics = {} } })
          end, "Organize Imports")
          map("n", "[d", function() vim.diagnostic.jump({ count = -1, float = true }) end, "Previous Diagnostic")
          map("n", "]d", function() vim.diagnostic.jump({ count = 1, float = true }) end,  "Next Diagnostic")
        end,
      })

      -- Neovim 0.11+ 네이티브 API (lspconfig v3 대응)
      -- 전역 capabilities: blink.cmp 자동완성과 모든 서버 연결
      vim.lsp.config("*", {
        capabilities = require("blink.cmp").get_lsp_capabilities(),
      })

      -- Kotlin: JetBrains 공식 kotlin-lsp (IntelliJ 기반, JBR 번들, JDK 25 지원)
      -- Mason bin: intellij-server (lspconfig 기본 cmd는 kotlin-lsp로 되어있어 override 필요)
      vim.lsp.config("kotlin_lsp", {
        cmd = { vim.fn.expand("~/.local/share/nvim/mason/bin/intellij-server"), "--stdio" },
        handlers = {
          ["window/showMessageRequest"] = function(err, result, ctx, config)
            -- Build tool conflict 메시지에서 자동으로 Gradle 선택
            if result and result.actions then
              for _, action in ipairs(result.actions) do
                if action.title:lower():find("gradle") then
                  return action
                end
              end
            end
            return vim.lsp.handlers["window/showMessageRequest"](err, result, ctx, config)
          end,
        },
      })

      -- Python: .venv(uv 등)를 루트에서 홈 디렉토리까지 위로 올라가며 찾아 pyright가 자동으로 사용
      -- (uv workspace처럼 멤버 패키지가 루트의 .venv를 공유하는 구조 대응)
      vim.lsp.config("pyright", {
        on_init = function(client)
          local root = client.root_dir or vim.fn.getcwd()
          local stop = vim.uv.os_homedir()
          local venv = vim.fs.find(".venv", { path = root, upward = true, stop = stop, type = "directory" })[1]
          local python = venv and vim.fs.joinpath(venv, "bin", "python")
          if python and vim.uv.fs_stat(python) then
            client.settings = vim.tbl_deep_extend("force", client.settings or {}, {
              python = { pythonPath = python },
            })
            client:notify("workspace/didChangeConfiguration", { settings = nil })
          elseif vim.fs.find("uv.lock", { path = root, upward = true, stop = stop })[1] then
            vim.notify("uv 프로젝트인데 .venv가 없습니다. `uv sync` 실행 후 :LspRestart 하세요.", vim.log.levels.WARN)
          end
        end,
      })

      -- Kubernetes: 경로 패턴 + 파일 내용(apiVersion/kind)으로 yamlls에 Kubernetes 스키마 연결
      local k8s_globs = {
        "**/k8s/**/*.{yaml,yml}", "**/kubernetes/**/*.{yaml,yml}",
        "**/manifests/**/*.{yaml,yml}", "**/deploy/**/*.{yaml,yml}",
        "*.k8s.{yaml,yml}",
      }
      vim.lsp.config("yamlls", {
        settings = {
          yaml = {
            schemas = { kubernetes = vim.deepcopy(k8s_globs) },
            schemaStore = { enable = true },
            validate = true, completion = true, hover = true,
          },
        },
      })

      -- 경로 패턴에 안 걸리는 매니페스트: 최상위 apiVersion/kind가 있으면 해당 파일을 스키마 대상에 추가
      -- (Helm 템플릿은 Go 템플릿 문법 때문에 오탐이 나므로 Chart.yaml 하위 templates/는 제외)
      local function attach_k8s_schema(bufnr)
        local client = vim.lsp.get_clients({ bufnr = bufnr, name = "yamlls" })[1]
        local path = vim.api.nvim_buf_get_name(bufnr)
        if not client or path == "" then return end
        if path:find("/templates/") and vim.fs.find("Chart.yaml", { path = vim.fs.dirname(path), upward = true })[1] then
          return
        end
        local has_api, has_kind = false, false
        for _, line in ipairs(vim.api.nvim_buf_get_lines(bufnr, 0, 200, false)) do
          has_api = has_api or line:match("^apiVersion:") ~= nil
          has_kind = has_kind or line:match("^kind:") ~= nil
        end
        if not (has_api and has_kind) then return end
        local schemas = client.settings.yaml.schemas
        local uri = vim.uri_from_bufnr(bufnr)
        if vim.tbl_contains(schemas.kubernetes, uri) then return end
        table.insert(schemas.kubernetes, uri)
        client:notify("workspace/didChangeConfiguration", { settings = client.settings })
      end
      vim.api.nvim_create_autocmd({ "LspAttach", "BufWritePost" }, {
        group = vim.api.nvim_create_augroup("YamlK8sSchema", { clear = true }),
        pattern = { "*.yaml", "*.yml" },
        callback = function(ev) attach_k8s_schema(ev.buf) end,
      })

      -- Python: hover는 pyright가 담당 (ruff와 중복 방지)
      vim.lsp.config("ruff", {
        on_attach = function(client) client.server_capabilities.hoverProvider = false end,
      })

      -- Java: SDKMAN에 설치된 JDK 중 메이저 버전별 최신 경로를 찾아 런타임으로 등록
      -- (배포판·패치 버전이 바뀌어도 경로를 고칠 필요 없음, 없는 버전은 건너뜀)
      local JDK_DEFAULT_MAJOR = 25
      local function sdkman_jdk(major)
        local dirs = vim.fn.glob(vim.fn.expand("~/.sdkman/candidates/java/") .. major .. "[.-]*", false, true)
        table.sort(dirs, function(a, b)
          return vim.version.lt(vim.fs.basename(a):match("^[%d.]+"), vim.fs.basename(b):match("^[%d.]+"))
        end)
        return dirs[#dirs]
      end
      local jdk_runtimes = {}
      for _, major in ipairs({ 25, 21 }) do
        local path = sdkman_jdk(major)
        if path then
          table.insert(jdk_runtimes, { name = "JavaSE-" .. major, path = path, default = major == JDK_DEFAULT_MAJOR })
        end
      end

      vim.lsp.config("jdtls", {
        settings = {
          java = {
            configuration = {
              runtimes = jdk_runtimes,
            },
            import = {
              gradle = { enabled = true, wrapper = { enabled = true } },
              maven  = { enabled = true },
            },
            autobuild   = { enabled = false },
            saveActions = { organizeImports = false },
          },
        },
      })

      -- Rust: rust-analyzer는 Mason이 아니라 rustup 컴포넌트(setup-rust.sh)로 설치한다.
      -- 툴체인과 버전이 맞아야 하므로 ~/.cargo/bin의 것을 쓰고, mason-lspconfig 자동 활성화 대상이
      -- 아니라서 직접 켠다. 저장할 때 검사는 cargo check 대신 clippy로 한다.
      vim.lsp.config("rust_analyzer", {
        settings = {
          ["rust-analyzer"] = {
            check = { command = "clippy" },
          },
        },
      })
      if vim.fn.executable("rust-analyzer") == 1 then
        vim.lsp.enable("rust_analyzer")
      end

      -- Mason: 서버 설치 + 자동 활성화
      require("mason").setup()
      -- 문서 전용 창(<leader>mo로 띄운 nvim)에서는 kotlin-lsp · jdtls를 켜지 않는다.
      -- 코드 창의 서버와 같은 프로젝트 인덱스를 잡으려다 lock 충돌로 실패하기 때문 (config/doc_window.lua)
      local automatic_enable = true
      if require("config.doc_window").is_doc_window() then
        automatic_enable = { exclude = { "kotlin_lsp", "jdtls" } }
      end
      require("mason-lspconfig").setup({
        ensure_installed = {
          "jdtls",
          "pyright", "ruff", "jsonls", "yamlls", "html", "cssls", "ts_ls",
          "marksman",
        },
        automatic_enable = automatic_enable,
      })
    end,
  },

-- ── blink.cmp (자동완성) ─────────────────────────────────────────────
  {
    "saghen/blink.cmp",
    version = "*",
    dependencies = {
      { "L3MON4D3/LuaSnip", version = "v2.*", dependencies = { "rafamadriz/friendly-snippets" } },
    },
    opts = {
      keymap   = { preset = "default", ["<CR>"] = { "accept", "fallback" } },
      snippets = { preset = "luasnip" },
      sources  = { default = { "lsp", "path", "snippets", "buffer" } },
      completion = {
        accept = { auto_brackets = { enabled = true } },
        documentation = { auto_show = true, auto_show_delay_ms = 200 },
      },
      signature = { enabled = true },
    },
  },

  -- ── DAP (디버깅) ─────────────────────────────────────────────────────
  {
    "mfussenegger/nvim-dap",
    dependencies = { "rcarriga/nvim-dap-ui", "nvim-neotest/nvim-nio" },
    config = function()
      local dap, dapui = require("dap"), require("dapui")
      dapui.setup()
      dap.listeners.after.event_initialized["dapui_config"]  = function() dapui.open() end
      dap.listeners.before.event_terminated["dapui_config"] = function() dapui.close() end
      dap.listeners.before.event_exited["dapui_config"]     = function() dapui.close() end
    end,
  },

  -- ── Python DAP (debugpy는 Mason이 설치) ──────────────────────────────
  {
    "mfussenegger/nvim-dap-python",
    ft = "python",
    dependencies = { "mfussenegger/nvim-dap" },
    config = function()
      require("dap-python").setup(vim.fn.expand("~/.local/share/nvim/mason/packages/debugpy/venv/bin/python"))
    end,
  },

  -- ── Mason (DAP 도구 별도 설치 관리) ─────────────────────────────────
  {
    "williamboman/mason.nvim",
    cmd   = "Mason",
    build = ":MasonUpdate",
    config = function()
      require("mason").setup()
      local mr = require("mason-registry")
      local function ensure_dap_tools()
        for _, tool in ipairs({ "java-debug-adapter", "java-test", "debugpy" }) do
          local p = mr.get_package(tool)
          if p and not p:is_installed() then p:install() end
        end
      end

      -- kotlin-lsp는 EAP 빌드라 2~3주마다 만료됨 → 시작 시 레지스트리 최신 버전과 다르면 자동 업데이트
      local function update_kotlin_lsp()
        local ok, p = pcall(mr.get_package, "kotlin-lsp")
        if not ok or not p or p:is_installing() then return end
        local latest = p:get_latest_version()
        local installed = p:is_installed() and p:get_installed_version() or nil
        if installed == latest then return end
        vim.notify(("kotlin-lsp 업데이트: %s → %s"):format(installed or "없음", latest), vim.log.levels.INFO)
        p:install({ version = latest }, function(success, err)
          vim.schedule(function()
            if success then
              vim.notify("kotlin-lsp 업데이트 완료. Kotlin 버퍼에서 :LspRestart 하세요.", vim.log.levels.INFO)
            else
              vim.notify("kotlin-lsp 업데이트 실패: " .. tostring(err), vim.log.levels.ERROR)
            end
          end)
        end)
      end

      local function on_registry_ready()
        ensure_dap_tools()
        update_kotlin_lsp()
      end
      if mr.refresh then mr.refresh(on_registry_ready) else on_registry_ready() end
    end,
  },

  -- ── 기타 코딩 도구 ───────────────────────────────────────────────────
  -- 주석 토글: 내장 gc / gcc에는 블록 주석이 없어 Comment.nvim을 사용
  -- (줄 주석 gcc / gc, 블록 주석 gbc / gb)
  { "numToStr/Comment.nvim", opts = {}, lazy = false },

  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    config = function()
      local npairs = require("nvim-autopairs")
      npairs.setup({
        check_ts       = true,
        disable_filetype = { "TelescopePrompt" },
        -- blink.cmp이 <CR>을 처리하므로 autopairs CR 규칙 비활성화
        map_cr = false,
      })
    end,
  },

  {
    "ThePrimeagen/refactoring.nvim",
    dependencies = { "nvim-lua/plenary.nvim", "nvim-treesitter/nvim-treesitter" },
    config = function() require("refactoring").setup() end,
    keys = {
      { "<leader>re", function() require("refactoring").refactor("Extract Function") end, mode = "x",          desc = "Extract Function" },
      { "<leader>rv", function() require("refactoring").refactor("Extract Variable") end, mode = "x",          desc = "Extract Variable" },
      { "<leader>ri", function() require("refactoring").refactor("Inline Variable") end,  mode = { "n", "x" }, desc = "Inline Variable" },
    },
  },

  {
    "folke/which-key.nvim",
    opts = {
      spec = {
        { "<leader>t",  group = "test" },
        { "<leader>c",  group = "code",      mode = { "n", "v" } },
        { "<leader>a",  group = "ai", mode = { "n", "v" } },
        { "<leader>b",  group = "buffer" },
        { "<leader>l",  group = "lsp" },
        { "<leader>m",  group = "multi-cursor/treesj" },
        { "<leader>r",  group = "refactor",  mode = { "n", "x" } },
        { "<leader>d",  group = "debug" },
        { "<leader>g",  group = "git" },
        { "<leader>gc", group = "conflict" },
        { "<leader>s",  group = "search" },
        { "<leader>x",  group = "trouble" },
      },
    },
  },

  { "kylechui/nvim-surround", version = "*", event = "VeryLazy",
    config = function() require("nvim-surround").setup({}) end },

  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    keys = {
      { "<leader>f", function() require("conform").format({ async = true, lsp_format = "fallback" }) end, desc = "Format Buffer" },
    },
    opts = function()
      local detect = require("config.format_detect")
      local util = require("conform.util")
      return {
      formatters_by_ft = {
        lua        = { "stylua" },
        -- 프로젝트 설정(pyproject, build.gradle, .editorconfig)을 보고 포매터 결정
        python     = detect.python,
        kotlin     = detect.kotlin,
        -- rustfmt는 Cargo.toml의 edition과 프로젝트 rustfmt.toml을 따른다
        rust       = { "rustfmt" },
        javascript = { "prettierd" },
        typescript = { "prettierd" },
        json       = { "prettierd" },
        html       = { "prettierd" },
        css        = { "prettierd" },
        markdown   = { "prettierd" },
        mdx        = { "prettierd" },
      },
      formatters = {
        ruff_fix    = { command = detect.venv_command("ruff") },
        ruff_format = { command = detect.venv_command("ruff") },
        black       = { command = detect.venv_command("black") },
        isort       = { command = detect.venv_command("isort") },
        -- ktlint는 stdin 입력이라 .editorconfig를 cwd 기준으로 찾음 → 프로젝트 루트에서 실행
        ktlint      = { cwd = util.root_file({ ".editorconfig", "settings.gradle.kts", "settings.gradle" }) },
      },
      format_on_save = function(bufnr)
        if vim.bo[bufnr].filetype == "kotlin" then return end
        return { timeout_ms = 500, lsp_format = "fallback" }
      end,
      }
    end,
  },
}
