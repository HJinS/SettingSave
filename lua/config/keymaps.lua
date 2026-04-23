-- =========================================================================
-- =  단축키 설정 (Keymaps)                                               =
-- =========================================================================

local keymap = vim.keymap.set

-- <Ctrl + j, k> 를 눌러서 이전, 다음 탭으로 이동
keymap("n", "<C-j>", ":tabprevious<CR>", { silent = true })
keymap("n", "<C-k>", ":tabnext<CR>", { silent = true })

-- <Shift + h, l> 를 눌러서 이전, 다음 버퍼로 전환 (smart-splits와 충돌 방지)
keymap("n", "<S-h>", ":bp<CR>", { silent = true, desc = "Previous Buffer" })
keymap("n", "<S-l>", ":bn<CR>", { silent = true, desc = "Next Buffer" })

-- <Ctrl + e> 최근 파일 목록 열기 (FZF)
keymap("n", "<C-e>", "<cmd>FzfLua oldfiles<CR>", { silent = true, desc = "Recent Files (FZF)" })

-- <leader>bd 를 눌러서 현재 버퍼 삭제
keymap("n", "<leader>bd", ":bp<bar>sp<bar>bn<bar>bd<CR>", { silent = true, desc = "Delete Buffer" })

-- <leader>1 ~ 9 를 눌러서 해당 순서의 버퍼로 즉시 이동
for i = 1, 9 do
    keymap("n", "<leader>" .. i, function() require("bufferline").go_to(i, true) end, { desc = "Go to buffer " .. i })
end

-- 하단 터미널 생성 (<Ctrl + 2>)
keymap("n", "<C-2>", function()
    vim.cmd("botright new")
    vim.cmd("terminal")
    vim.cmd("resize 10")
    vim.opt_local.winfixheight = true
    vim.opt_local.number = false
    vim.fn.feedkeys("iLS_COLORS=$LS_COLORS:'di=1;33:ln=36'\r", "n")
end, { silent = true, desc = "Bottom Terminal Setup" })

-- yank 에 영향을 주는 d/c 명령 수정 (기존 init.vim 설정 유지)
keymap("n", "c", "d", { noremap = true })
keymap("v", "c", "d", { noremap = true })
keymap("n", "cc", "dd", { noremap = true })
keymap("n", "C", "Dv;", { noremap = true })

-- 프로젝트 검색 단축 명령어 (기존 init.vim 설정 복구)
vim.api.nvim_create_user_command("PR", "Telescope neovim-project discover", {})

-- Git 단축 명령어 (모호함 방지)
vim.api.nvim_create_user_command("G", function(opts)
  vim.cmd("Git " .. opts.args)
end, { nargs = "*" })

-- <C-t> 는 나중에 nvim-tree 설정 파일에서 정의하겠습니다.

-- [LSP 기능] coc.nvim 공통 매핑 (어떤 언어에서든 작동)
keymap("n", "gd", "<Plug>(coc-definition)", { silent = true, desc = "Go to Definition (COC)" })
keymap("n", "gy", "<Plug>(coc-type-definition)", { silent = true, desc = "Go to Type Definition (COC)" })
keymap("n", "gi", "<Plug>(coc-implementation)", { silent = true, desc = "Go to Implementation (COC)" })
keymap("n", "gr", "<Plug>(coc-references)", { silent = true, desc = "Go to References (COC)" })
keymap("n", "K", ":call CocActionAsync('doHover')<CR>", { silent = true, desc = "Show Hover Info (COC)" })
keymap("n", "<leader>rn", "<Plug>(coc-rename)", { silent = true, desc = "Rename Symbol" })
keymap("n", "<leader>ca", "<Plug>(coc-codeaction-cursor)", { silent = true, desc = "Code Action" })

-- [에러/경고 확인] 이전/다음 진단(Diagnostic) 이동
keymap("n", "[g", "<Plug>(coc-diagnostic-prev)", { silent = true, desc = "Previous Diagnostic" })
keymap("n", "]g", "<Plug>(coc-diagnostic-next)", { silent = true, desc = "Next Diagnostic" })

-- [에러 목록 보기] 모든 에러 리스트 팝업 (COC 전용)
keymap("n", "<leader>le", "<CMD>CocList diagnostics<CR>", { silent = true, desc = "Open COC Diagnostic List" })

-- [에러 상세 보기] 현재 줄의 상세 에러 메시지 팝업
keymap("n", "<leader>ld", "<CMD>call CocAction('diagnosticInfo')<CR>", { silent = true, desc = "Show Line Diagnostic Info" })

-- [에러 목록 보기] Trouble 플러그인 연동 (이미 editor.lua에 등록됨)
-- <leader>xx : 프로젝트 전체 에러 리스트
-- <leader>xX : 현재 파일 에러 리스트

-- [테스트 실행 통합] Java는 coc-java, Kotlin은 Gradle Wrapper 사용 (jsDB 대응)
local function run_test(scope)
    local ft = vim.bo.filetype
    if ft == "java" then
        local cmd = (scope == "file") and "java.test.run.file" or "java.test.run"
        vim.cmd("CocCommand " .. cmd)
    elseif ft == "kotlin" then
        -- 1. Gradle Wrapper 찾기 (상위 디렉토리 탐색)
        local gradlew = vim.fn.findfile("gradlew", ".;")
        if gradlew == "" then
            print("gradlew를 찾을 수 없습니다. 프로젝트 루트에서 실행 중인지 확인하세요.")
            return
        end

        local test_target = ""
        if scope == "file" then
            -- 파일 전체 테스트
            test_target = "--tests *" .. vim.fn.expand("%:t:r") .. "*"
        else
            -- 현재 커서 위치의 테스트 (Kotest 대응)
            local line = vim.api.nvim_get_current_line()
            local test_name = line:match('"(.-)"') or line:match("'(.-)'")
            if not test_name then
                test_name = vim.fn.expand("<cword>")
            end
            test_target = "--tests *" .. test_name .. "*"
        end

        -- 2. 하단 터미널을 열고 Gradle 실행 (jsDB 프로젝트 대응)
        vim.cmd("botright 10new")
        local full_gradlew = vim.fn.fnamemodify(gradlew, ":p")
        local project_root = vim.fn.fnamemodify(full_gradlew, ":h")
        
        -- 실행 시 절대 경로를 사용하고, 프로젝트 루트에서 실행되도록 보장
        vim.fn.termopen("cd " .. project_root .. " && " .. full_gradlew .. " test " .. test_target)
        vim.cmd("startinsert")
    else
        print("현재 파일타입(" .. ft .. ")은 테스트 실행을 지원하지 않습니다.")
    end
end

keymap("n", "<leader>tr", function() run_test("nearest") end, { desc = "Run Nearest Test (COC/Gradle)" })
keymap("n", "<leader>tf", function() run_test("file") end, { desc = "Run File Tests (COC/Gradle)" })

-- [디버깅] 중단점 설정 (nvim-dap)
keymap("n", "<leader>db", function() require("dap").toggle_breakpoint() end, { desc = "Toggle Breakpoint" })
keymap("n", "<leader>dc", function() require("dap").continue() end, { desc = "Continue Debugging" })

-- [파일 비교] Git 상관없이 두 파일 비교하기 (Telescope 활용)
keymap("n", "<leader>dc", function()
    local telescope = require("telescope.builtin")
    local actions = require("telescope.actions")
    local action_state = require("telescope.actions.state")

    telescope.find_files({
        prompt_title = "Compare current file with...",
        attach_mappings = function(prompt_bufnr, map)
            actions.select_default:replace(function()
                local selection = action_state.get_selected_entry()
                actions.close(prompt_bufnr)
                -- 선택한 파일을 수직 분할로 열고 diff 모드 활성화
                vim.cmd("vert diffsplit " .. selection.value)
            end)
            return true
        end,
    })
end, { desc = "Compare current file with..." })
