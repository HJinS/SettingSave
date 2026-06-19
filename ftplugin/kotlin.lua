-- =========================================================================
-- =  Kotlin 파일 설정 (Gradle Build & Quickfix 연동)                     =
-- =========================================================================

-- 단축키 매핑 함수 (buffer-local)
local function map(mode, lhs, rhs, desc)
  vim.keymap.set(mode, lhs, rhs, { buffer = true, silent = true, desc = desc })
end

-- 포맷팅 및 들여쓰기
vim.bo.expandtab = true
vim.bo.shiftwidth = 4
vim.bo.tabstop = 4
vim.bo.softtabstop = 4

-- [Gradle Build 설정]
-- 1. 프로젝트 루트 및 gradlew 찾기 (상위 디렉토리로 올라가며 탐색)
local function find_gradlew()
    local current_dir = vim.fn.expand("%:p:h")
    local root = vim.fs.find({ "gradlew", "build.gradle", "build.gradle.kts" }, {
        path = current_dir,
        upward = true,
        stop = vim.env.HOME
    })[1]
    
    if root then
        local root_dir = vim.fn.fnamemodify(root, ":h")
        local gradlew_path = root_dir .. "/gradlew"
        if vim.fn.executable(gradlew_path) == 1 then
            return gradlew_path, root_dir
        end
    end
    return nil, nil
end

local gradlew_path, project_root = find_gradlew()
-- 기본 명령어를 assemble에서 build로 변경 (사용자의 터미널 실행과 일치화)
local build_cmd = gradlew_path and (gradlew_path .. " build") or "gradle build"

-- makeprg 설정 ( :make 사용 시 )
vim.opt_local.makeprg = build_cmd
-- 2. 비동기 빌드 및 알림 기능
local function async_make()
    local lines = {}
    local cmd = build_cmd

    if project_root then
        cmd = "cd " .. project_root .. " && " .. build_cmd
    end

    vim.notify("Building (build): " .. (project_root or "current dir"), vim.log.levels.INFO, { title = "Gradle Build Started" })

    vim.fn.jobstart(cmd, {
        on_stdout = function(_, data)
            if data then vim.list_extend(lines, data) end
        end,
        on_stderr = function(_, data)
            if data then vim.list_extend(lines, data) end
        end,
        on_exit = function(_, exit_code)
            -- 결과를 Quickfix 리스트에 넣음
            vim.fn.setqflist({}, " ", {
                title = "Kotlin Build",
                lines = lines,
                efm = vim.bo.errorformat
            })

            -- 성공 여부 판단 로직 강화: 종료 코드 + 로그 내용 검사
            local is_success = (exit_code == 0)
            if is_success then
                for _, line in ipairs(lines) do
                    if line:match("BUILD FAILED") then
                        is_success = false
                        break
                    end
                end
            end

            if is_success then
                vim.notify("Build Successful! ✅", vim.log.levels.INFO, { title = "Gradle Build" })
            else
                local msg = "Build Failed! ❌ (Exit: " .. exit_code .. ")"
                vim.notify(msg, vim.log.levels.ERROR, { title = "Gradle Build" })
                -- 에러가 있을 때 자동으로 Quickfix 목록(Trouble) 열기
                -- Trouble v3+ 버전의 명령어로 수정하고 pcall로 안전하게 실행
                pcall(function()
                    vim.cmd("Trouble qflist toggle")
                end)
            end
        end,
    })
end


-- 3. 터미널 빌드 (진행 상황을 직접 눈으로 보고 싶을 때)
local function terminal_make()
    local cmd = build_cmd
    if project_root then
        cmd = "cd " .. project_root .. " && " .. build_cmd
    end
    
    vim.cmd("botright 10new")
    vim.fn.termopen(cmd)
    vim.cmd("startinsert")
end

-- 단축키 등록
map("n", "<leader>mb", async_make, "Async Build")
map("n", "<leader>mt", terminal_make, "Terminal Build (Check Logs)")

-- 3. Kotlin/Gradle 에러 포맷 설정 (Quickfix list 파싱용)
-- 실제 로그 예시: e: file:///Users/jin/git/jsDB/src/test/kotlin/storage/DiskManagerTest.kt:22:81 Unresolved reference...
-- %E (Error start), %W (Warning start), %f (File), %l (Line), %c (Column), %m (Message)
vim.opt_local.errorformat = [[%Ee: file://%f:%l:%c %m,%Ee: %f:%l:%c: %m,%Ee: %f: (%l, %c): %m,%Ww: file://%f:%l:%c %m,%Ww: %f:%l:%c: %m,%Ww: %f: (%l, %c): %m,%E%f:%l:%c: error: %m,%W%f:%l:%c: warning: %m,%-G%.%#]]

-- [참고] 빌드 후 :make 실행 후 <leader>xQ 를 누르면 Trouble 플러그인을 통해 에러 목록을 볼 수 있습니다.
