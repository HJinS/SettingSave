-- =========================================================================
-- =  기본 설정 (Options)                                                 =
-- =========================================================================

local opt = vim.opt

-- 리더 키(Leader key)를 Space로 설정
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- 외부 언어 provider는 쓰는 플러그인이 없으므로 끈다
-- (pynvim / neovim npm 설치 불필요, 시작 시 provider 탐색 생략, :checkhealth 경고 제거)
vim.g.loaded_python3_provider = 0
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0

-- 줄 번호를 표시한다.
opt.number = true

-- 탭 설정 (4칸)
opt.tabstop = 4
opt.shiftwidth = 4
opt.expandtab = true
opt.softtabstop = 4

-- 괄호 짝 강조
opt.showmatch = true

-- 하위 디렉터리 탐색 경로 추가
opt.path:append("**")

-- 탐색 결과 강조
opt.hlsearch = true

-- 항상 상단에 탭 라인을 출력
opt.showtabline = 2

-- 행 표시선 (999로 설정해서 사실상 비활성화 상태 유지)
opt.colorcolumn = "999"

-- 실시간 강조 (nvim substitute)
opt.inccommand = "nosplit"

-- OS 클립보드와 동기화
opt.clipboard = "unnamedplus"

-- TrueColor 지원 (GUI-Color)
opt.termguicolors = true

-- 모든 마우스 기능 사용
opt.mouse = "a"

-- 마우스 스크롤 민감도 설정 (수직 1줄씩, 수평 2칸씩)
opt.mousescroll = "ver:1,hor:2"

-- 뷰 옵션에서 options 제거
opt.viewoptions:remove("options")

-- 업데이트 시간 (기본 4000ms -> 300ms)
opt.updatetime = 300

-- 폴딩 설정 (nvim-ufo 필수)
opt.foldcolumn = "1"
opt.foldlevel = 99
opt.foldlevelstart = 99
opt.foldenable = true

-- 임시 파일 관리 (프로젝트 폴더에 생기지 않도록 설정)
opt.backup = false        -- 백업 파일 생성 안 함
opt.writebackup = false   -- 파일을 쓰기 전에 백업하지 않음
opt.swapfile = false      -- 스왑 파일(.swp) 생성 안 함
opt.undofile = true       -- 대신 Undo 이력은 Neovim 전용 폴더에 기록 (UndoTree 용)

opt.signcolumn = "number"

-- 투명 배경 등 색상 관련 함수 (기존 AdaptColors)
-- Catppuccin의 자체 투명 설정을 사용하려면 아래 자동 명령을 비활성화해야 합니다.
_G.AdaptColors = function()
    -- vim.api.nvim_set_hl(0, "Normal", { bg = "NONE", ctermbg = "NONE" })
    -- vim.api.nvim_set_hl(0, "NonText", { bg = "NONE", ctermbg = "NONE" })
    -- vim.api.nvim_set_hl(0, "EndOfBuffer", { bg = "NONE", ctermbg = "NONE" })
    -- vim.api.nvim_set_hl(0, "SignColumn", { bg = "NONE", ctermbg = "NONE" })
    -- vim.api.nvim_set_hl(0, "VertSplit", { bg = "NONE", ctermbg = "NONE" })
    -- vim.api.nvim_set_hl(0, "FloatBorder", { bg = "NONE" })
end

-- 색상 테마 적용 시 자동 실행 (필요 시에만 활성화)
-- vim.api.nvim_create_autocmd("ColorScheme", {
--     callback = function()
--         _G.AdaptColors()
--     end,
-- })

-- MDX 파일타입 감지 및 treesitter 파서 연결
vim.filetype.add({ extension = { mdx = "mdx" } })
vim.treesitter.language.register("markdown", "mdx")

-- Markdown은 긴 문장이 많으므로 화면 폭에서 줄바꿈 (단어 단위, 들여쓰기 유지)
vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("MarkdownWrap", { clear = true }),
    pattern = { "markdown", "mdx" },
    callback = function()
        vim.opt_local.wrap = true
        vim.opt_local.linebreak = true
        vim.opt_local.breakindent = true
    end,
})

-- 탭 사이즈 변경 함수 (기존 SetTab)
_G.SetTab = function(size)
    vim.opt.shiftwidth = size
    vim.opt.tabstop = size
    vim.opt.softtabstop = size
end

-- GUI 폰트 설정 (Neovim GVim/Neovide용)
opt.guifont = "D2KodingLigature Nerd Font Mono:h13"
-- GUI 줄 간격 (터미널 nvim은 kitty의 modify_font cell_height를 따름)
opt.linespace = 4
