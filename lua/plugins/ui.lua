-- =========================================================================
-- =  UI & 테마 설정 (Dressing, Lualine 최적화)                           =
-- =========================================================================

return {
  -- Catppuccin 테마
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000,
    opts = {
      flavour = "latte",
      color_overrides = {
        latte = {
          base = "#f4ede8",
          mantle = "#e8e0d7",
          crust = "#dbd0c5",
        },
      },
      integrations = {
        treesitter = true,

        lualine = true,
        nvimtree = true,
        fzf = true,
        gitsigns = true,
        telescope = { enabled = true, style = "nvchad" },
        indent_blankline = { enabled = true, colored_indent_levels = true },
        noice = true,
        notify = true,
        which_key = true,
      },
      custom_highlights = function(colors)
        return {
          -- 팝업창 배경을 조금 더 어둡게(latte에서는 crust가 더 어두움) 하고 테두리 색상 강조
          NormalFloat = { bg = colors.base },
          FloatBorder = { fg = colors.blue, bg = colors.base },
          Pmenu = { bg = colors.crust, fg = colors.text },
          PmenuSel = { bg = colors.surface0, fg = colors.blue, style = { "bold" } },
          Cursor = { bg = "#000000", fg = "#ffffff" },
          lCursor = { bg = "#000000", fg = "#ffffff" },
        }
      end,
    },
    config = function(_, opts)
      require("catppuccin").setup(opts)
      vim.cmd.colorscheme("catppuccin")
      vim.api.nvim_set_hl(0, "Cursor", { bg = "#000000", fg = "#ffffff" })
      vim.api.nvim_set_hl(0, "lCursor", { bg = "#000000", fg = "#ffffff" })
    end,
  },

  -- LSP Progress (상태 표시)
  {
    "j-hui/fidget.nvim",
    opts = {
      notification = {
        window = { winblend = 0 },
      },
    },
  },

  -- Noice.nvim (UI 개편: 메시지, 커맨드라인, 팝업)
  {
    "folke/noice.nvim",
    event = "VeryLazy",
    dependencies = {
      "MunifTanjim/nui.nvim",
      "folke/snacks.nvim", -- Snacks.notifier 사용을 위해 의존성 추가
    },
    opts = {
      lsp = {
        progress = {
          enabled = true,
          format = "lsp_progress",
          view = "mini", -- 우측 하단에 작게 플로팅으로 표시
        },
        override = {
          -- ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
        },
      },
      presets = {
        bottom_search = true,
        command_palette = true,
        long_message_to_split = true,
        inc_rename = false,
        lsp_doc_border = true, -- 이 부분을 true로 변경하여 테두리를 활성화합니다.
      },
      routes = {
        {
          filter = {
            event = "msg_show",
            any = {
              { find = "cancelled" },
              { find = "method textDocument/hover" },
            },
          },
          opts = { skip = true },
        },
      },
    },
  },

  -- Snacks.nvim (종합 선물 세트: 대시보드, 알림, 유틸리티)
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    opts = {
      bigfile = { enabled = true },
      dashboard = { enabled = true },
      notifier = { enabled = true, timeout = 3000 },
      quickfile = { enabled = true },
      statuscolumn = { enabled = false }, -- 마크 표시 방지를 위해 비활성화
      words = { enabled = true },
      scroll = { enabled = false },
      bufdelete = { enabled = true }, -- 버퍼 삭제 기능 활성화
      styles = {
        notification = {
          wo = { wrap = true }
        }
      }
    },
    keys = {
      { "<leader>n",  function() Snacks.notifier.show_history() end, desc = "Notification History" },
      { "<leader>un", function() Snacks.notifier.hide() end, desc = "Dismiss All Notifications" },
      -- Zen: 현재 버퍼만 가운데 120칸 폭으로 띄워 긴 문서를 읽기 쉽게 (다시 누르면 원래대로)
      { "<leader>z",  function() Snacks.zen() end, desc = "Zen 모드 토글" },
    },
  },


  -- Colorful Window Separators (현재 창 경계선 강조)
  {
    "nvim-zh/colorful-winsep.nvim",
    config = true,
    event = { "WinNew" },
  },

  -- Dropbar (클릭 가능한 브레드크럼) - CursorMoved마다 LSP 호출로 스크롤 성능 저하
  -- {
  --   "Bekaboo/dropbar.nvim",
  --   dependencies = {
  --     "nvim-telescope/telescope-fzf-native.nvim",
  --     "nvim-tree/nvim-web-devicons",
  --   },
  --   config = function()
  --     require("dropbar").setup()
  --   end,
  -- },

  -- Modes (모드별 라인 색상 강조)
  {
    "mvllow/modes.nvim",
    tag = "v0.2.0",
    opts = {
      colors = {
        copy = "#f5a97f", -- Catppuccin Peach
        delete = "#ed8796", -- Catppuccin Red
        insert = "#8bd5ca", -- Catppuccin Teal
        visual = "#c6a0f6", -- Catppuccin Mauve
      },
      line_opacity = 0.15,
      set_cursor = false,
      set_cursorline = true,
      set_cursorcolumn = false,
      set_number = true,
      ignore_filetypes = { "NvimTree", "TelescopePrompt" },
    },
  },

  -- Dressing.nvim (Noice와 연동되어 보조 UI 제공)
  {
    "stevearc/dressing.nvim",
    opts = {
      input = { enabled = false }, -- Noice가 처리하므로 비활성화
      select = {
        backend = { "fzf_lua", "telescope", "builtin" },
      },
    },
  },

  -- Navic (코드 컨텍스트 엔진 - Lualine 보다 먼저 선언)
  {
    "SmiteshP/nvim-navic",
    dependencies = { "neovim/nvim-lspconfig" },
    lazy = true,
    init = function()
      vim.g.navic_silence = true
    end,
    opts = {
      highlight = true,
      separator = "  ", -- > 대신 안전한 아이콘 사용
      depth_limit = 5,
    },
  },

  -- Lualine (상태바 + Navic 컨텍스트)
  {
    "nvim-lualine/lualine.nvim",
    dependencies = {
      "nvim-tree/nvim-web-devicons",
      "SmiteshP/nvim-navic",
    },
    config = function()
      local has_navic, navic = pcall(require, "navic")

      require("lualine").setup({
        options = {
          theme = "auto",
          component_separators = { left = "|", right = "|" },
          section_separators = { left = "", right = "" },
          disabled_filetypes = { statusline = { "dashboard", "alpha", "ministarter" } },
        },
        sections = {
          lualine_a = { { "mode", separator = { left = "" }, right_padding = 2 } },
          lualine_b = { 
            { "filename", path = 1 }, -- path = 1 은 상대 경로 표시
            "branch" 
          },
          lualine_c = {
            {
              function() return navic.get_location() end,
              cond = function() return has_navic and navic.is_available() end
            }
          },
          lualine_x = { "encoding", "filetype" },
          lualine_y = { "progress" },
          lualine_z = { { "location", separator = { right = "" }, left_padding = 2 } },
        },
      })
    end,
  },

  -- Bufferline (상단 탭바)
  {
    "akinsho/bufferline.nvim",
    version = "*",
    dependencies = "nvim-tree/nvim-web-devicons",
    config = function()
      require("bufferline").setup({
        options = {
          mode = "buffers",
          numbers = "ordinal", -- 상단 바에 순서대로 번호 표시
          separator_style = "slant",
          offsets = { { filetype = "NvimTree", text = "File Explorer", text_align = "left", separator = true } },
        },
      })
    end,
  },

  -- Indent Blankline
  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    opts = {},
  },

  -- Rainbow Delimiters
  {
    "HiPhish/rainbow-delimiters.nvim",
    dependencies = "nvim-treesitter/nvim-treesitter",
    lazy = false,
  },

  -- Render Markdown (마크다운 실시간 렌더링)
  {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    opts = {
      file_types = { "markdown", "mdx" },
      -- 인라인 코드: 회색 배경 상자 대신 글자색만 (한글 문장 사이 상자가 많으면 문장이 끊겨 보임)
      code = { highlight_inline = "@markup.raw.markdown_inline" },
      -- 표: 본문 행 사이에도 가로선을 그려 행 구분 (긴 셀이 여러 줄로 감길 때 특히 필요)
      pipe_table = { grid = true },
    },
    ft = { "markdown", "mdx" },
  },

  -- Markdown 브라우저 미리보기 (편집하는 대로 반영되고 커서 위치를 따라 스크롤)
  -- 미리보기 창을 다른 모니터에 띄워 두고 nvim에서는 편집만 하는 용도
  {
    "iamcco/markdown-preview.nvim",
    cmd = { "MarkdownPreview", "MarkdownPreviewStop", "MarkdownPreviewToggle" },
    ft = { "markdown" },
    -- 플러그인 GitHub 릴리스의 미리 빌드된 바이너리를 받아 설치 (node 불필요).
    -- 플러그인 함수 mkdp#util#install 은 터미널 창을 띄워 비동기로 돌아 headless 설치에서 실패하므로 스크립트를 직접 실행한다.
    build = "cd app && ./install.sh",
    init = function()
      vim.g.mkdp_filetypes = { "markdown" }
      -- 브라우저 탭 하나를 계속 재사용하고, 다른 Markdown 버퍼로 옮기면 그 파일을 보여준다
      vim.g.mkdp_combine_preview = 1
      vim.g.mkdp_combine_preview_auto_refresh = 1
      -- 코드 버퍼로 옮겨도 미리보기 창을 닫지 않는다 (다른 모니터에 띄워 두기 위함)
      vim.g.mkdp_auto_close = 0
    end,
  },

  -- Nvim-Colorizer (코드 내 색상 시각화) - CSS/HTML 파일에서만 활성화
  {
    "NvChad/nvim-colorizer.lua",
    ft = { "css", "scss", "html", "javascript", "typescript", "lua" },
    config = function()
      require("colorizer").setup()
    end,
  },

  -- Aerial (Tagbar 대체 - LSP/Treesitter 기반으로 대형 파일에서도 빠름)
  {
    "stevearc/aerial.nvim",
    dependencies = {
       "nvim-treesitter/nvim-treesitter",
       "nvim-tree/nvim-web-devicons"
    },
    config = function()
      require("aerial").setup({
        -- 파일이 열릴 때 자동으로 aerial을 부착
        on_attach = function(bufnr)
          -- 파일 로컬 단축키 설정 (필요시)
        end,
        -- 창 배치 및 너비 설정
        layout = {
          min_width = 30,
          max_width = 40,
          default_direction = "right", -- 오른쪽에 열리도록 설정
          placement = "edge",          -- 전체 에디터의 오른쪽 끝에 배치
        },
        -- 사용할 백엔드 (treesitter 우선, 없으면 LSP)
        backends = { "treesitter", "lsp", "markdown", "man" },
        -- 기호 표시 설정
        show_guides = true,
        -- 포커스 설정 (창을 열 때 자동으로 포커스 이동하지 않음)
        attach_mode = "global",
        -- 창 내에서 항목 선택 시 자동으로 닫히지 않도록(필요 시 토글로만) 설정
        close_on_select = false,
      })
    end,
  },
}
