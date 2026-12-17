local commands = {}
local removed_paths = {}

os.execute = function(command)
    table.insert(commands, command)
    if command:find("fail%-tar") then
        return 1
    end
    return 0
end

local orig_remove = os.remove
os.remove = function(path)
    table.insert(removed_paths, path)
    return true
end

local test = require("vfox.test")

local plugin = test.load({
    os = "linux",
    arch = "amd64",
})

local tricky_dir = "/tmp/my dir/a$b'c$(id)`pwd`\\x"
plugin:PostInstall({
    rootPath = "/tmp/my dir",
    sdkInfo = {
        jdtls = { name = "jdtls", version = "1.61.0", path = tricky_dir .. "/" },
    },
})

assert(#commands == 1, "expected 1 Unix tar command")
assert(
    commands[1] == "tar -xzf '/tmp/my dir/a$b'\\''c$(id)`pwd`\\x/jdtls.bin' -C '/tmp/my dir/a$b'\\''c$(id)`pwd`\\x'",
    "unexpected Unix tar command: " .. tostring(commands[1])
)
assert(#removed_paths == 1 and removed_paths[1] == tricky_dir .. "/jdtls.bin")

local ok_tar_fail = pcall(function()
    plugin:PostInstall({
        rootPath = "/tmp",
        sdkInfo = {
            jdtls = { name = "jdtls", version = "1.61.0", path = "/tmp/fail-tar" },
        },
    })
end)
assert(not ok_tar_fail, "expected non-zero tar exit code to fail PostInstall")

os.remove = orig_remove
