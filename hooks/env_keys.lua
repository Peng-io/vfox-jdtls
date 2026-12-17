--- 把 jdtls 的启动脚本目录加入 PATH
--- @param ctx table
--- @field ctx.main table 主 SDK 信息（vfox 1.1.1+ 推荐字段）
--- @field ctx.path string SDK 安装目录（旧版兼容回退）
function PLUGIN:EnvKeys(ctx)
    local sdkPath = (ctx.main and ctx.main.path) or ctx.path
    return {
        {
            key = "PATH",
            value = sdkPath .. "/bin",
        },
    }
end
