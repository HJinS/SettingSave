-- =========================================================================
-- =  문서 전용 창 (Markdown을 새 kitty 창의 nvim으로 옮기기)                  =
-- =========================================================================
-- 문서는 왼쪽 모니터, 코드는 오른쪽 모니터처럼 nvim 두 개를 나란히 쓸 때 사용한다.
-- 새 nvim은 NVIM_DOC_WINDOW=1 환경변수로 띄우고, coding.lua가 이 값을 보고 kotlin-lsp·jdtls를 켜지 않는다.
-- (같은 프로젝트에 이 서버가 두 개 뜨면 프로젝트 인덱스 DB lock을 두고 충돌해 두 번째 서버가 실패한다)
-- kitty.conf의 allow_remote_control · listen_on 설정이 필요하다.

local M = {}

local ENV_NAME = "NVIM_DOC_WINDOW"

function M.is_doc_window()
    return vim.env[ENV_NAME] == "1"
end

local function notify(msg, level)
    vim.notify(msg, level, { title = "문서 창" })
end

-- 현재 버퍼를 새 kitty OS 창의 nvim으로 옮긴다.
-- 같은 파일을 nvim 두 개가 열면 swap 경고가 나므로, 저장하고 이쪽 버퍼를 닫은 뒤 새 창을 띄운다.
function M.move_current_buffer()
    local listen_on = vim.env.KITTY_LISTEN_ON
    if not listen_on or listen_on == "" then
        notify("kitty 원격 제어 소켓이 없습니다. kitty.conf 변경 후 kitty를 완전히 종료했다가 다시 켜세요.", vim.log.levels.ERROR)
        return
    end
    if vim.fn.executable("kitty") == 0 then
        notify("kitty 명령을 찾을 수 없습니다.", vim.log.levels.ERROR)
        return
    end

    local buf = vim.api.nvim_get_current_buf()
    local file = vim.api.nvim_buf_get_name(buf)
    if file == "" or vim.bo[buf].buftype ~= "" then
        notify("파일로 저장된 버퍼만 옮길 수 있습니다.", vim.log.levels.WARN)
        return
    end
    if vim.bo[buf].modified then
        vim.cmd.write()
    end
    Snacks.bufdelete({ buf = buf })

    local cmd = {
        "kitty", "@", "--to", listen_on, "launch",
        "--type=os-window",
        "--cwd", vim.fn.getcwd(),
        "--env", ENV_NAME .. "=1",
        vim.v.progpath, file,
    }
    vim.system(cmd, { text = true }, vim.schedule_wrap(function(result)
        if result.code == 0 then
            return
        end
        -- 실패하면 닫았던 파일을 다시 연다
        vim.cmd.edit(vim.fn.fnameescape(file))
        notify("새 창을 열지 못했습니다: " .. vim.trim(result.stderr or ""), vim.log.levels.ERROR)
    end))
end

return M
