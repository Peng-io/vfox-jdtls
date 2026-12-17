local commands = {}
local removed_paths = {}

os.execute = function(command)
    table.insert(commands, command)
    return 0
end

local orig_remove = os.remove
os.remove = function(path)
    table.insert(removed_paths, path)
    return true
end

local test = require("vfox.test")

local plugin = test.load({
    os = "windows",
    arch = "amd64",
})

local space_dir = "C:\\Users\\First Last\\.vfox\\cache\\jdtls\\v-1.61.0\\jdtls-1.61.0"
plugin:PostInstall({
    rootPath = "C:\\Users\\First Last\\.vfox\\cache\\jdtls\\v-1.61.0",
    sdkInfo = {
        jdtls = { name = "jdtls", version = "1.61.0", path = space_dir .. "\\" },
    },
})
assert(#commands == 1, "expected 1 Windows tar command")
assert(
    commands[1] == '""%SystemRoot%\\System32\\tar.exe" -xzf "' .. space_dir .. '\\jdtls.bin" -C "' .. space_dir .. '""',
    "unexpected Windows tar command: " .. tostring(commands[1])
)
assert(#removed_paths == 1 and removed_paths[1] == space_dir .. "\\jdtls.bin")

local ok_unsafe = pcall(function()
    plugin:PostInstall({
        rootPath = "C:\\tmp",
        sdkInfo = {
            jdtls = { name = "jdtls", version = "1.61.0", path = "C:\\Users\\%USER%\\jdtls" },
        },
    })
end)
assert(not ok_unsafe, "expected Windows cmd % expansion char to be rejected")

local ok_missing = pcall(function()
    plugin:PostInstall({ rootPath = "C:\\tmp", sdkInfo = {} })
end)
assert(not ok_missing, "expected missing sdkInfo.jdtls to raise an error")

os.remove = orig_remove
