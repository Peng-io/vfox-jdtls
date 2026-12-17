local test = require("vfox.test")

local plugin = test.load({
    os = "windows",
    arch = "amd64",
})

local envs = plugin:EnvKeys({
    main = { name = "jdtls", version = "1.61.0", path = "/new/main/path" },
    path = "/legacy/ignored",
})
assert(#envs == 1 and envs[1].key == "PATH" and envs[1].value == "/new/main/path/bin")

local legacy = plugin:EnvKeys({
    path = "/legacy/only/path",
})
assert(#legacy == 1 and legacy[1].key == "PATH" and legacy[1].value == "/legacy/only/path/bin")
