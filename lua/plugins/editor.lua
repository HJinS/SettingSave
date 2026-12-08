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

  -- Smart-Splits (현대적인 창 이동 및 크기 조절)
  {
    "mrjones2014/smart-splits.nvim",
    opts = {},
    keys = {
      { "<A-h>", function() require("smart-splits").resize_left() end, desc = "Resize Left" },
      { "<A-j>", function() require("smart-splits").resize_down() end, desc = "Resize Down" },
      { "<A-k>", function() require("smart-splits").resize_up() end, desc = "Resize Up" },
      { "<A-l>", function() require("smart-splits").resize_right() end, desc = "Resize Right" },
      { "<C-h>", function() require("smart-splits").move_cursor_left() end, desc = "Move Left" },
      { "<C-j>", function() require("smart-splits").move_cursor_down() end, desc = "Move Down" },
      { "<C-k>", function() require("smart-splits").move_cursor_up() end, desc = "Move Up" },
      { "<C-l>", function() require("smart-splits").move_cursor_right() end, desc = "Move Right" },
    },
  },

  -- Multi-Cursor (현대적인 멀티 커서)
  {
    "jake-stewart/multicursor.nvim",
    branch = "1.0", -- 안정적인 1.0 브랜치 사용 권장
    config = function()
      local mc = require("multicursor-nvim")
      mc.setup()

      local set = vim.keymap.set

      -- 커서 추가 및 이동
      set({ "n", "v" }, "<leader>mj", function() mc.lineAddCursor(1) end, { desc = "Add Cursor Down" })
      set({ "n", "v" }, "<leader>mk", function() mc.lineAddCursor(-1) end, { desc = "Add Cursor Up" })
      set({ "n", "v" }, "<leader>mn", function() mc.matchAddCursor(1) end, { desc = "Add Cursor for Next Match" })
      set({ "n", "v" }, "<leader>mN", function() mc.matchAddCursor(-1) end, { desc = "Add Cursor for Prev Match" })
      
      -- 현재 일치하는 단어 모두 커서 추가
      set({ "n", "v" }, "<leader>ma", mc.matchAllAddCursors, { desc = "Add Cursors for All Matches" })

      -- 커서 해제
      set("n", "<Esc>", function()
        if not mc.cursorsEnabled() then
          mc.enableCursors()
        elseif mc.hasCursors() then
          mc.clearCursors()
        else
          vim.cmd("noh")
        end
      end, { desc = "Clear Cursors / Stop Highlight" })
    end,
  },

  -- TreeSJ (코드 블록 Split/Join 토글)
  {
    "Wansmer/treesj",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    keys = {
      { "<leader>m", function() require("treesj").toggle() end, desc = "Toggle TreeSJ (Split/Join)" },
    },
    opts = { use_default_keymaps = false },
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

  -- Git Conflict (깔쌈한 충돌 해결 도구)
  {
    "akinsho/git-conflict.nvim",
    version = "*",
    config = function()
      require("git-conflict").setup({
        default_mappings = false, -- 사용자 정의 단축키 사용을 위해 기본 매핑 비활성화
        highlights = {
          incoming = "DiffText",
          current = "DiffAdd",
        },
      })
    end,
    keys = {
      { "[x", "<Plug>(git-conflict-prev-conflict)", desc = "Previous Conflict" },
      { "]x", "<Plug>(git-conflict-next-conflict)", desc = "Next Conflict" },
      { "<leader>gco", "<Plug>(git-conflict-ours)", desc = "Conflict: Choose Ours" },
      { "<leader>gct", "<Plug>(git-conflict-theirs)", desc = "Conflict: Choose Theirs" },
      { "<leader>gcb", "<Plug>(git-conflict-both)", desc = "Conflict: Choose Both" },
      { "<leader>gcn", "<Plug>(git-conflict-none)", desc = "Conflict: Choose None" },
      { "<leader>gcq", "<cmd>GitConflictListQf<cr>", desc = "Conflict: List to Quickfix" },
    },
  },

  -- nvim-treesitter-context (스크롤 시 상단에 함수/클래스명 고정)
  {
    "nvim-treesitter/nvim-treesitter-context",
    event = { "BufReadPost", "BufNewFile" },
    opts = { mode = "cursor", max_lines = 1, min_window_height = 40 },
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

  -- nvim-treesitter (main 브랜치 = v1.0+ rewrite)
  --   rewrite의 setup()은 install_dir만 받는다. 예전 ensure_installed / highlight 옵션은 무시되므로
  --   파서는 install()로 설치하고, 하이라이트는 FileType에서 vim.treesitter.start()로 직접 켠다.
  --   rewrite는 lazy 로딩을 지원하지 않으므로 lazy = false. 파서 컴파일에 tree-sitter CLI 필요.
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      -- 설치돼 있으면 건너뛰고, 없는 파서만 백그라운드로 설치
      require("nvim-treesitter").install({
        "java", "python", "kotlin", "javascript", "typescript", "lua", "vim",
        "vimdoc", "query", "html", "css", "json", "yaml", "bash", "markdown",
        "markdown_inline", "c", "cpp",
      })

      -- 파서가 있는 모든 파일타입에서 Treesitter 하이라이트 시작 (없으면 조용히 regex 하이라이트 유지)
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("TreesitterHighlight", { clear = true }),
        callback = function(ev)
          local lang = vim.treesitter.language.get_lang(ev.match)
          if lang then pcall(vim.treesitter.start, ev.buf, lang) end
        end,
      })
    end,
  },

  -- Treesitter Textobjects (AST 기준 함수/클래스 이동·선택, main 브랜치 = nvim-treesitter rewrite 대응)
  --   ]f [f / ]F [F : 다음/이전 함수 시작 / 끝      af if : 함수 전체/본문 선택
  --   ]c [c / ]C [C : 다음/이전 클래스 시작 / 끝    ac ic : 클래스 전체/본문 선택
  --   diff 모드에서는 ]c [c 가 기본 동작(다음/이전 변경 위치)을 유지
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    config = function()
      require("nvim-treesitter-textobjects").setup({
        select = { lookahead = true },
        move = { set_jumps = true },
      })
      local move = require("nvim-treesitter-textobjects.move")
      local select = require("nvim-treesitter-textobjects.select")
      local nxo = { "n", "x", "o" }

      local function jump(fn, query, diff_key)
        return function()
          if diff_key and vim.wo.diff then return vim.cmd.normal({ diff_key, bang = true }) end
          move[fn](query, "textobjects")
        end
      end
      local moves = {
        { "]f", "goto_next_start",     "@function.outer", "다음 함수 시작" },
        { "[f", "goto_previous_start", "@function.outer", "이전 함수 시작" },
        { "]F", "goto_next_end",       "@function.outer", "다음 함수 끝" },
        { "[F", "goto_previous_end",   "@function.outer", "이전 함수 끝" },
        { "]c", "goto_next_start",     "@class.outer",    "다음 클래스 시작", "]c" },
        { "[c", "goto_previous_start", "@class.outer",    "이전 클래스 시작", "[c" },
        { "]C", "goto_next_end",       "@class.outer",    "다음 클래스 끝" },
        { "[C", "goto_previous_end",   "@class.outer",    "이전 클래스 끝" },
      }
      for _, m in ipairs(moves) do
        vim.keymap.set(nxo, m[1], jump(m[2], m[3], m[5]), { desc = m[4] })
      end

      local selects = {
        { "af", "@function.outer", "함수 전체" }, { "if", "@function.inner", "함수 본문" },
        { "ac", "@class.outer",    "클래스 전체" }, { "ic", "@class.inner",    "클래스 본문" },
      }
      for _, s in ipairs(selects) do
        vim.keymap.set({ "x", "o" }, s[1], function() select.select_textobject(s[2], "textobjects") end, { desc = s[3] })
      end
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
    config = function()
      local fzf = require("fzf-lua")
      fzf.setup({
        winopts = {
          height = 0.85,
          width = 0.80,
          preview = {
            layout = "vertical",
            vertical = "down:45%",
          },
        },
      })
      -- 단축키를 config 안에서 직접 설정하여 우선순위 확보
      vim.keymap.set("n", "<C-p>", "<cmd>FzfLua files<cr>", { silent = true })
      vim.keymap.set("n", "<C-g>", "<cmd>FzfLua git_files<cr>", { silent = true })
      vim.keymap.set("n", "<C-f>", "<cmd>FzfLua live_grep<cr>", { silent = true })
      vim.keymap.set("n", "<leader>bb", "<cmd>FzfLua buffers<cr>", { silent = true, desc = "Buffer List" })
      -- <C-o> 는 Vim 기본 점프 리스트 뒤로 가기 (gd 후 복귀) 로 남겨둔다
      vim.keymap.set("n", "<C-e>", "<cmd>FzfLua oldfiles<cr>", { silent = true, desc = "Recent Files" })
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

      -- AI CLI를 래핑 없이 오른쪽 세로 분할 터미널로 띄움
      --   :Claude [args] / :Agy [args]  → 인자 붙여 새로 시작 (예: :Claude -c)
      --   <leader>al / <leader>ag       → 숨기기/보이기 (세션 없으면 새로 시작)
      --   <leader>aL / <leader>aG       → -c 로 이전 대화 이어서 시작
      local Terminal = require("toggleterm.terminal").Terminal
      local AI_PANE_RATIO = 0.4
      local function pane_width() return math.floor(vim.o.columns * AI_PANE_RATIO) end

      local function ai_cli(name, bin, key)
        local term
        local function start(args)
          if term then term:shutdown() end
          local cmd = (args and args ~= "") and (bin .. " " .. args) or bin
          local new_term
          new_term = Terminal:new({
            cmd = cmd, direction = "vertical", hidden = true,
            on_exit = function() if term == new_term then term = nil end end,
          })
          term = new_term
          term:toggle(pane_width())
        end
        local function toggle()
          if term then term:toggle(pane_width()) else start("") end
        end

        vim.api.nvim_create_user_command(name, function(o) start(o.args) end,
          { nargs = "*", desc = name .. " CLI 시작 (인자 전달)" })
        vim.keymap.set("n", "<leader>a" .. key, toggle, { desc = name .. " 터미널 토글" })
        vim.keymap.set("n", "<leader>a" .. key:upper(), function() start("-c") end,
          { desc = name .. " 이전 대화 이어서 (-c)" })
      end
      ai_cli("Claude", "claude", "l")
      ai_cli("Agy",    "agy",    "g")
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
          "~/git/second-brain/*",
          "~/git/deprecated/*",
          "~/git/dure-ai/*"
        },
        last_session_on_startup = false,
        dashboard_mode = false,
      })
    end,
  },

  { "mbbill/undotree", keys = { { "<leader>u", vim.cmd.UndotreeToggle, desc = "Toggle Undotree" } } },

  -- 커서 아래 단어 하이라이트 (LSP → treesitter → regex 순 자동 폴백)
  {
    "RRethy/vim-illuminate",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      delay = 300,
      large_file_cutoff = 2000,
    },
    config = function(_, opts)
      require("illuminate").configure(opts)
    end,
  },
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
