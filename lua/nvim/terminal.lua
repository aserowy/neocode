local M = {}

function M.setup()
    vim.g.netrw_banner = 0
    vim.g.netrw_winsize = 25

    if require("nvim.os").is_windows then
        require("barbecue.ui").toggle(false)

        if vim.fn.executable("pwsh") == 1 then
            vim.opt.shell = "pwsh"
        else
            vim.opt.shell = "powershell"
        end

        vim.opt.shellcmdflag =
        "-NoLogo -NoProfile -ExecutionPolicy RemoteSigned -Command [Console]::InputEncoding=[Console]::OutputEncoding=[System.Text.Encoding]::UTF8;"
        vim.opt.shellredir = "-RedirectStandardOutput %s -NoNewWindow -Wait"
        vim.opt.shellpipe = "2>&1 | Out-File -Encoding UTF8 %s; exit $LastExitCode"
        vim.opt.shellquote = ""
        vim.opt.shellxquote = ""
    end

    local autocmd = vim.api.nvim_create_autocmd

    autocmd("BufEnter", {
        pattern = "term://*",
        command = "startinsert",
    })

    autocmd("TermOpen", {
        pattern = "*",
        command = "startinsert | setlocal nonumber norelativenumber",
    })

    autocmd("TermClose", {
        callback = function(args)
            local path = vim.b[args.buf].broot and require("nvim.broot").selection()
            if not path then
                vim.cmd("b# | bd#")
                return
            end

            vim.schedule(function()
                local win = vim.fn.bufwinid(args.buf)
                if win ~= -1 then
                    vim.api.nvim_win_call(win, function()
                        vim.cmd.edit(vim.fn.fnameescape(path))
                    end)
                end

                if vim.api.nvim_buf_is_valid(args.buf) then
                    vim.api.nvim_buf_delete(args.buf, { force = true })
                end
            end)
        end,
    })

    local usercmd = vim.api.nvim_create_user_command

    usercmd("Vterm", "vsplit | term", { nargs = 0 })
    usercmd("Xterm", "split | term", { nargs = 0 })
end

function M.open_file_manager_tui(split)
    local broot = require("nvim.broot")
    if broot.is_executable then
        broot.open(split)
        return
    end

    if split ~= "" then
        vim.cmd(split)
    end

    vim.cmd("Explore")
end

return M
