-- =========================================================================
-- =  Kotlin 파일 설정 (Gradle Build & Quickfix 연동)                     =
-- =========================================================================

local function map(mode, lhs, rhs, desc)
  vim.keymap.set(mode, lhs, rhs, { buffer = true, silent = true, desc = desc })
end

-- 포맷팅 및 들여쓰기
vim.bo.expandtab = true
vim.bo.shiftwidth = 4
vim.bo.tabstop = 4
vim.bo.softtabstop = 4

--[Gradle 루트 탐색]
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
local compile_cmd = gradlew_path and (gradlew_path .. " compileKotlin") or "gradle compileKotlin"
local build_cmd   = gradlew_path and (gradlew_path .. " build")         or "gradle build"

vim.opt_local.makeprg = build_cmd

-- [공통 비동기 실행 함수]
local _running_job = nil

local function async_gradle(cmd, title, opts)
    opts = opts or {}

    -- 이전 작업이 실행 중이면 취소
    if _running_job then
        vim.fn.jobstop(_running_job)
        _running_job = nil
    end

    local lines = {}
    local full_cmd = project_root and ("cd " .. project_root .. " && " .. cmd) or cmd

    if not opts.silent then
        vim.notify("Running: " .. title .. "…", vim.log.levels.INFO, { title = "Gradle" })
    end

    _running_job = vim.fn.jobstart(full_cmd, {
        on_stdout = function(_, data) if data then vim.list_extend(lines, data) end end,
        on_stderr = function(_, data) if data then vim.list_extend(lines, data) end end,
        on_exit = function(_, exit_code)
            _running_job = nil

            local is_success = (exit_code == 0)
            if is_success then
                for _, line in ipairs(lines) do
                    if line:match("BUILD FAILED") then
                        is_success = false
                        break
                    end
                end
            end

            vim.fn.setqflist({}, " ", {
                title = title,
                lines = lines,
                efm = vim.bo.errorformat
            })

            if is_success then
                if not opts.silent then
                    vim.notify("✅ " .. title .. " succeeded", vim.log.levels.INFO, { title = "Gradle" })
                end
                -- 에러 없으면 Trouble 닫기
                pcall(function() vim.cmd("Trouble qflist close") end)
            else
                vim.notify("❌ " .. title .. " failed", vim.log.levels.ERROR, { title = "Gradle" })
                pcall(function() vim.cmd("Trouble qflist open") end)
            end
        end,
    })
end

-- [저장 시 자동 컴파일 - 실제 컴파일러로 에러 검출]
local augroup = vim.api.nvim_create_augroup("KotlinAutoCompile_" .. vim.api.nvim_get_current_buf(), { clear = true })
vim.api.nvim_create_autocmd("BufWritePost", {
    group = augroup,
    buffer = 0,
    callback = function()
        async_gradle(compile_cmd, "compileKotlin", { silent = true })
    end,
})

-- [단축키]
map("n", "<leader>mc", function() async_gradle(compile_cmd, "compileKotlin") end, "Compile Kotlin (Fast)")
map("n", "<leader>mb", function() async_gradle(build_cmd, "build") end,           "Build (Full)")
map("n", "<leader>mt", function()
    local cmd = build_cmd
    if project_root then cmd = "cd " .. project_root .. " && " .. build_cmd end
    vim.cmd("botright 10new")
    vim.fn.jobstart(cmd, { term = true })
    vim.cmd("startinsert")
end, "Terminal Build (Check Logs)")

-- [Kotlin/Gradle 에러 포맷 (Quickfix 파싱)]
-- e: file:///path/to/File.kt:22:81 Unresolved reference...
vim.opt_local.errorformat = [[%Ee: file://%f:%l:%c %m,%Ee: %f:%l:%c: %m,%Ee: %f: (%l, %c): %m,%Ww: file://%f:%l:%c %m,%Ww: %f:%l:%c: %m,%Ww: %f: (%l, %c): %m,%E%f:%l:%c: error: %m,%W%f:%l:%c: warning: %m,%-G%.%#]]
