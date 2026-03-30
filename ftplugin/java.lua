local home = os.getenv("HOME")
local project_name = vim.fn.fnamemodify(vim.fn.getcwd(), ":p:h:t")
local workspace_dir = home .. "/.local/share/nvim/jdtls-workspace/" .. project_name

-- [자바 전용 단축키 강제 설정] 
local opts = { buffer = true, silent = true }
vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
vim.keymap.set("n", "gi", vim.lsp.buf.implementation, opts)
vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)

-- Mason에서 설치한 디버그/테스트 번들 경로 찾기 (경로 패턴 강화)
local bundles = {}
local mason_path = home .. "/.local/share/nvim/mason/packages/"

-- 1. Java Debug Adapter 번들 추가
-- Mason 구조상 보통 extension/server/ 하위에 위치함
local debug_bundle_path = vim.fn.glob(mason_path .. "java-debug-adapter/extension/server/com.microsoft.java.debug.plugin-*.jar", true)
if debug_bundle_path ~= "" then
  table.insert(bundles, debug_bundle_path)
end

-- 2. Java Test 번들 추가
local test_bundles_path = vim.fn.glob(mason_path .. "java-test/extension/server/*.jar", true)
if test_bundles_path ~= "" then
  for _, bundle in ipairs(vim.split(test_bundles_path, "\n")) do
    if bundle ~= "" then
      table.insert(bundles, bundle)
    end
  end
end

local capabilities = vim.lsp.protocol.make_client_capabilities()
local extendedClientCapabilities = require("jdtls").extendedClientCapabilities
extendedClientCapabilities.resolveAdditionalTextEditsSupport = true

local config = {
  cmd = { "jdtls", "-data", workspace_dir, "--jvm-arg=-Xmx3G" },
  root_dir = require("jdtls.setup").find_root({ ".git", "mvnw", "gradlew", "pom.xml", "build.gradle" }),
  capabilities = capabilities,
  
  -- 중요: 번들을 jdtls 초기화 옵션에 넣습니다.
  init_options = {
    bundles = bundles,
    extendedClientCapabilities = extendedClientCapabilities,
  },

  handlers = {
    -- (기존 핸들러 유지)
    ["textDocument/publishDiagnostics"] = vim.lsp.with(
      vim.lsp.diagnostic.on_publish_diagnostics, {
        underline = true,
        virtual_text = { spacing = 4, prefix = "●" },
        severity_sort = true,
      }
    ),
    ["textDocument/hover"] = vim.lsp.with(
      vim.lsp.handlers.hover, { border = "rounded" }
    ),
    ["textDocument/signatureHelp"] = vim.lsp.with(
      vim.lsp.handlers.signature_help, { border = "rounded" }
    ),
  },
  
  settings = {
    java = {
      signatureHelp = { enabled = true },
      contentProvider = { preferred = "fernflower" },
      completion = { enabled = true },
      format = { enabled = true },
      configuration = {
        updateBuildConfiguration = "automatic", -- build.gradle 수정 시 자동 반영
      },
      eclipse = {
        downloadSources = true,
      },
      maven = {
        downloadSources = true,
      },
      implementationsCodeLens = {
        enabled = true,
      },
      referencesCodeLens = {
        enabled = true,
      },
      references = {
        includeDecompiledSources = true,
      },
      import = {
        gradle = {
          enabled = true,
          wrapper = { enabled = true },
        },
        maven = {
          enabled = true,
        },
        exclusions = {
          "**/node_modules/**", "**/.git/**", "**/build/**", "**/target/**", "**/bin/**", "**/.metadata/**", "**/.settings/**"
        }
      },
      project = {
        importIgnore = {
          "**/node_modules/**", "**/.git/**", "**/build/**", "**/target/**", "**/bin/**"
        }
      }
    },
  },
  
  on_attach = function(client, bufnr)
    -- Navic 연결 시 안전하게 모듈 존재 여부 확인
    local status_ok, navic = pcall(require, "navic")
    if status_ok and client.server_capabilities.documentSymbolProvider then
      navic.attach(client, bufnr)
    end

    -- 디버깅 관련 설정 (jdtls 전용)
    if client.name == "jdtls" then
      -- DAP 설정 및 메인 클래스 설정
      require("jdtls").setup_dap({ hotcodereplace = "auto" })
      require("jdtls.dap").setup_dap_main_class_configs()
    end
  end,
}

-- 서버 시작
require("jdtls").start_or_attach(config)
