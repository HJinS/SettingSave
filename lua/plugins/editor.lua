-- =========================================================================
-- =  편집 편의 기능 (최신 nvim-treesitter Rewrite 버전 기준)           =
-- =========================================================================

return {
  -- Flash (화면 내 초고속 점프)
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {},
    keys = {
      { "s", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash" },
      { "S", mode = { "n", "x", "o" }, function() require("flash").treesitter() end, desc = "Flash Treesitter" },
    },
  },

  -- Oil (텍스트 버퍼 방식 파일 매니저)
  {
    "stevearc/oil.nvim",
    opts = {
      default_file_explorer = false,
      columns = { "icon" },
      view_options = { show_hidden = true },
      skip_confirm_for_simple_edits = true, -- 간단한 수정은 확인창 없이 바로 저장
    },
    keys = {
      { "-", "<CMD>Oil<CR>", desc = "Open parent directory in Oil" },
    },
  },

  -- Mini.files (컬럼 방식 파일 매니저 - 현대적 탐색기)
  {
    "echasnovski/mini.files",
    version = false,
    config = function()
      require("mini.files").setup()
    end,
    keys = {
      { "<leader>e", function() require("mini.files").open() end, desc = "Open Mini.files" },
    },
  },

  -- Trouble (에러/진단 통합 리스트)
  {
    "folke/trouble.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {},
    keys = {
      { "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", desc = "Diagnostics (Trouble)" },
      { "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Buffer Diagnostics (Trouble)" },
      { "<leader>cs", "<cmd>Trouble symbols toggle focus=false<cr>", desc = "Symbols (Trouble)" },
      { "<leader>cl", "<cmd>Trouble lsp toggle focus=false win.position=right<cr>", desc = "LSP Definitions / references / ... (Trouble)" },
      { "<leader>xL", "<cmd>Trouble loclist toggle<cr>", desc = "Location List (Trouble)" },
      { "<leader>xQ", "<cmd>Trouble qflist toggle<cr>", desc = "Quickfix List (Trouble)" },
    },
  },

  -- nvim-treesitter-context (스크롤 시 상단에 함수/클래스명 고정)
  {
    "nvim-treesitter/nvim-treesitter-context",
    event = { "BufReadPost", "BufNewFile" },
    opts = { mode = "cursor", max_lines = 3 },
  },

  -- Snacks utility keys (Lazygit, Git 등)
  {
    "folke/snacks.nvim",
    opts = {}, -- ui.lua에서 기본 설정됨
    keys = {
      { "<leader>gg", function() Snacks.lazygit() end, desc = "Lazygit" },
      { "<leader>gl", function() Snacks.git.blame_line() end, desc = "Git Blame Line" },
      { "<leader>gB", function() Snacks.gitbrowse() end, desc = "Git Browse" },
    },
  },

  -- Grug-far (강력한 프로젝트 단위 검색 및 치환)
  {
    "MagicDuck/grug-far.nvim",
    opts = { headerMaxWidth = 80 },
    keys = {
      { "<leader>sr", function() require('grug-far').open({ transient = true }) end, desc = "Search and Replace (Grug-far)" },
    },
  },

  -- nvim-ufo (현대적인 코드 폴딩)
  {
    "kevinhwang91/nvim-ufo",
    dependencies = { "kevinhwang91/promise-async" },
    event = "BufReadPost",
    opts = {
      provider_selector = function(bufnr, filetype, buftype)
        return { "treesitter", "indent" }
      end,
    },
    config = function(_, opts)
      local handler = function(virtText, lnum, endLnum, width, truncate)
        local newVirtText = {}
        local suffix = ("  󰁂 %d "):format(endLnum - lnum)
        local sufWidth = vim.fn.strdisplaywidth(suffix)
        local targetWidth = width - sufWidth
        local curWidth = 0
        for _, chunk in ipairs(virtText) do
          local chunkText = chunk[1]
          local chunkWidth = vim.fn.strdisplaywidth(chunkText)
          if targetWidth > curWidth + chunkWidth then
            table.insert(newVirtText, chunk)
          else
            chunkText = truncate(chunkText, targetWidth - curWidth)
            local hlGroup = chunk[2]
            table.insert(newVirtText, { chunkText, hlGroup })
            chunkWidth = vim.fn.strdisplaywidth(chunkText)
            if curWidth + chunkWidth < targetWidth then
              suffix = suffix .. (" "):rep(targetWidth - curWidth - chunkWidth)
            end
            break
          end
          curWidth = curWidth + chunkWidth
        end
        table.insert(newVirtText, { suffix, "MoreMsg" })
        return newVirtText
      end
      opts.fold_virt_text_handler = handler
      require("ufo").setup(opts)

      -- 단축키 설정
      vim.keymap.set("n", "zR", require("ufo").openAllFolds, { desc = "Open all folds" })
      vim.keymap.set("n", "zM", require("ufo").closeAllFolds, { desc = "Close all folds" })
    end,
  },

  -- Which-Key (단축키 길잡이)
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      spec = {
        { "<leader>g", group = "git" },
        { "<leader>x", group = "trouble" },
        { "<leader>s", group = "search" },
      },
    },
  },

  -- Todo Comments (할 일 하이라이트)
  {
    "folke/todo-comments.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {},
  },

  -- nvim-treesitter (최신 v1.0+ rewrite 버전 대응)
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      local ts = require("nvim-treesitter")

      -- 최신 방식의 setup 호출
      ts.setup({
        -- 파서 설치 (최신 방식은 install 함수를 따로 쓰기도 하지만 setup 내에서도 가능)
        ensure_installed = {
          "java", "python", "kotlin", "javascript", "typescript", "lua", "vim", 
          "vimdoc", "query", "html", "css", "json", "yaml", "bash", "markdown"
        },
        highlight = {
          enable = true,
          additional_vim_regex_highlighting = false,
        },
        indent = { enable = true },
      })

      -- 자바 파일이 열릴 때 Treesitter 하이라이트를 강제로 시작 (최신 권장 방식)
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "java",
        callback = function()
          vim.treesitter.start()
        end,
      })
    end,
  },

  -- Telescope
  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function() end,
  },

  -- FZF-Lua (fzf.vim의 현대적 대체제)
  {
    "ibhagwan/fzf-lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    keys = {
      { "<C-p>", function() require("fzf-lua").files() end, desc = "FZF Files" },
      { "<C-g>", function() require("fzf-lua").git_files() end, desc = "FZF Git Files" },
      { "<C-f>", function() require("fzf-lua").live_grep() end, desc = "FZF Live Grep (RG)" },
      { "<C-o>", function() require("fzf-lua").buffers() end, desc = "FZF Buffers" },
      { "<C-e>", function() require("fzf-lua").oldfiles() end, desc = "Recent Files" }, -- 최근 파일 단축키
    },
    config = function()
      local fzf = require("fzf-lua")
      fzf.setup({
        -- 기본 프로필 사용 (fzf-preview 에러 방지)
        winopts = {
          height = 0.85,
          width = 0.80,
          preview = {
            layout = "vertical",
            vertical = "down:45%",
          },
        },
      })
    end,
  },

  -- Diffview (최강의 Git Diff 시각화 도구)
  {
    "sindrets/diffview.nvim",
    dependencies = "nvim-lua/plenary.nvim",
    cmd = { "DiffviewOpen", "DiffviewFileHistory" },
    keys = {
      { "<leader>gd", "<cmd>DiffviewOpen<cr>", desc = "Open Diffview" },
      { "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", desc = "Current File History (Diffview)" },
    },
  },

  -- Gitsigns (라인 수정 표시 및 팝업 미리보기)
  {
    "lewis6991/gitsigns.nvim",
    config = function()
      require("gitsigns").setup({
        on_attach = function(bufnr)
          local gs = package.loaded.gitsigns
          local function map(mode, l, r, opts)
            opts = opts or {}
            opts.buffer = bufnr
            vim.keymap.set(mode, l, r, opts)
          end
          -- 단축키 설정
          map("n", "<leader>gp", gs.preview_hunk, { desc = "Preview Hunk (Popup)" })
          map("n", "<leader>gr", gs.reset_hunk, { desc = "Reset Hunk" })
        end
      })
    end,
  },

  -- ToggleTerm
  {
    "akinsho/toggleterm.nvim",
    version = "*",
    config = function()
      require("toggleterm").setup({
        size = 20,
        open_mapping = [[<c-\>]],
        direction = "float",
        float_opts = { border = "curved" },
      })
      vim.keymap.set("n", "to", ":ToggleTerm<CR>", { silent = true })
    end,
  },

  -- Project Manager
  {
    "coffebar/neovim-project",
    dependencies = { "Shatur/neovim-session-manager" },
    lazy = false,
    priority = 100,
    config = function()
      require("session_manager").setup({
        autoload_mode = "disabled",
        autosave_ignore_dirs = { "~" },
      })
      require("neovim-project").setup({
        projects = {
          "~/PycharmProjects/danbi/sre/*",
          "~/PycharmProjects/danbi/*",
          "~/SpringStudy/*",
          "~/git/*",
        },
        last_session_on_startup = false,
        dashboard_mode = false,
      })
    end,
  },

  { "mbbill/undotree", keys = { { "<leader>u", vim.cmd.UndotreeToggle, desc = "Toggle Undotree" } } },
  -- 북마크 (저장 위치 고정)
  {
    "MattesGroeger/vim-bookmarks",
    config = function()
      -- 프로젝트 폴더에 .bookmarks 파일이 생기는 것을 방지
      vim.g.bookmark_save_per_working_dir = 0
      vim.g.bookmark_auto_save = 1
    end
  },
}
