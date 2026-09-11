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
        coc_nvim = true,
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
        -- coc.nvim 사용 시 중복 방지를 위해 일부 기능 비활성화 또는 조정 가능
        override = {
          -- ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
          -- ["vim.lsp.util.styled_pauses"] = true,
          ["signature.enabled"] = false, -- coc-signature와 충돌 방지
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
      scroll = { enabled = true }, -- 스무스 스크롤 활성화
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
    },
  },


  -- Colorful Window Separators (현재 창 경계선 강조)
  {
    "nvim-zh/colorful-winsep.nvim",
    config = true,
    event = { "WinNew" },
  },

  -- Dropbar (클릭 가능한 브레드크럼)
  {
    "Bekaboo/dropbar.nvim",
    dependencies = {
      "nvim-telescope/telescope-fzf-native.nvim",
      "nvim-tree/nvim-web-devicons",
    },
    config = function()
      require("dropbar").setup()
    end,
  },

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

  -- Lualine (상태바 + COC 연동 + Navic 컨텍스트)
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { 
      "nvim-tree/nvim-web-devicons",
      "SmiteshP/nvim-navic",
    },
    config = function()
      -- COC 상태 정보를 가져오는 함수 (인덱싱 진행률 등) - 안전하게 처리
      local function coc_status()
        local status = vim.g.coc_status or ""
        -- 제어 문자 및 문제가 될 수 있는 문자 제거 (E539 방지)
        return status:gsub("[<>]", "")
      end

      -- COC 진단 정보를 가져오는 함수
      local function coc_diagnostic()
        local info = vim.b.coc_diagnostic_info
        if not info then return "" end
        local msgs = {}
        if info.error and info.error > 0 then table.insert(msgs, " " .. info.error) end
        if info.warning and info.warning > 0 then table.insert(msgs, " " .. info.warning) end
        return table.concat(msgs, " ")
      end

      -- Navic 모듈 확인 (에러 방지)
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
              coc_status, 
              color = { fg = "#fab387" } 
            },
            { coc_diagnostic, color = { fg = "#ff6c6b" } },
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
    opts = { file_types = { "markdown", "mdx", "Avante" } },
    ft = { "markdown", "mdx" },
  },

  -- Nvim-Colorizer (코드 내 색상 시각화)
  {
    "NvChad/nvim-colorizer.lua",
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
        -- 사용할 백엔드 (coc.nvim 사용 시 lsp보다 treesitter가 더 정확할 수 있음)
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
