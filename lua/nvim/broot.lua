-- replaced with the store path by default.nix
local executable = "broot"

local M = {
    is_executable = vim.fn.executable(executable) == 1,
}

local selection_file = os.tmpname()
local nvim_conf_file = os.tmpname() .. ".hjson"

-- enter on a file writes its path to --verb-output and quits broot;
-- directories keep broot's default enter behavior (focus)
local nvim_conf = [[
verbs: [
    {
        invocation: "nvim_open"
        key: "enter"
        apply_to: "file"
        cmd: ":write_output {file};:quit"
    }
]
]]

local function user_conf_file()
    local dirs = {}

    if vim.env.BROOT_CONFIG_DIR then
        table.insert(dirs, vim.env.BROOT_CONFIG_DIR)
    end

    if require("nvim.os").is_windows then
        table.insert(dirs, (vim.env.APPDATA or "") .. "/dystroy/broot/config")
    else
        table.insert(dirs, (vim.env.XDG_CONFIG_HOME or (vim.env.HOME .. "/.config")) .. "/broot")
        table.insert(dirs, vim.env.HOME .. "/Library/Application Support/org.dystroy.broot")
    end

    for _, dir in ipairs(dirs) do
        for _, name in ipairs({ "conf.hjson", "conf.toml" }) do
            local path = dir .. "/" .. name
            if vim.fn.filereadable(path) == 1 then
                return path
            end
        end
    end

    return nil
end

local function write_nvim_conf()
    if vim.fn.filereadable(nvim_conf_file) == 1 then
        return
    end

    vim.fn.writefile(vim.split(nvim_conf, "\n"), nvim_conf_file)
end

local function root_of_current_buffer()
    local name = vim.api.nvim_buf_get_name(0)

    if name ~= "" and vim.fn.filereadable(name) == 1 then
        return vim.fn.fnamemodify(name, ":p:h")
    end

    if name ~= "" and vim.fn.isdirectory(name) == 1 then
        return vim.fn.fnamemodify(name, ":p")
    end

    return vim.fn.getcwd()
end

function M.open(split)
    write_nvim_conf()
    vim.fn.delete(selection_file)

    local conf = nvim_conf_file
    local user_conf = user_conf_file()
    if user_conf then
        conf = user_conf .. ";" .. conf
    end

    local root = root_of_current_buffer()

    if split ~= "" then
        vim.cmd(split)
    end

    vim.cmd("enew")
    vim.fn.jobstart({ executable, "--conf", conf, "--verb-output", selection_file, root }, { term = true })
    vim.b.broot = true
end

-- returns the selected path, or nil if broot was left without selecting a file
function M.selection()
    if vim.fn.filereadable(selection_file) ~= 1 then
        return nil
    end

    local lines = vim.fn.readfile(selection_file)
    vim.fn.delete(selection_file)

    local path = vim.trim(table.concat(lines, "\n"))
    if path == "" or vim.fn.filereadable(path) ~= 1 then
        return nil
    end

    return path
end

return M
