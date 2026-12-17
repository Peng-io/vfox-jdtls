local jdtls = require("jdtls")

local function hasNoCacheFlag(ctx)
    if type(ctx) ~= "table" or type(ctx.args) ~= "table" then
        return false
    end
    for _, arg in ipairs(ctx.args) do
        if arg == "--no-cache" then
            return true
        end
    end
    return false
end

--- 返回所有可安装的 1.x 版本（降序，最新版本在前）
--- @param ctx table 上下文（含 args）
--- @return table 版本列表
function PLUGIN:Available(ctx)
    if hasNoCacheFlag(ctx) and RUNTIME ~= nil and RUNTIME.pluginDirPath ~= nil and RUNTIME.pluginDirPath ~= "" then
        pcall(os.remove, RUNTIME.pluginDirPath .. "/.available.cache")
    end

    local versions, err = jdtls.fetchVersions()
    if versions == nil then
        error(err)
    end

    local result = {}
    for _, version in ipairs(versions) do
        result[#result + 1] = { version = version }
    end
    return result
end
