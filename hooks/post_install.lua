local function shellQuote(value)
    return "'" .. value:gsub("'", "'\\''") .. "'"
end

--- 解压 PreInstall 原样落盘的发布包
--- vfox 内置的 tar 解压会剥掉第一层目录，而 JDT.LS 的包顶层直接是 bin/、plugins/、config_*，
--- 剥掉后会摊平并让各平台 config.ini 互相覆盖，因此改用系统 tar。
--- @param ctx table
--- @field ctx.sdkInfo table 按 SDK 名索引的安装信息
function PLUGIN:PostInstall(ctx)
    local sdkInfo = ctx.sdkInfo["jdtls"]
    if sdkInfo == nil then
        error("未找到 jdtls 的安装信息")
    end

    local installPath = (sdkInfo.path or ""):gsub("[/\\]+$", "")
    if installPath == "" then
        error("无效的 jdtls 安装路径")
    end

    local isWindows = string.lower(RUNTIME.osType or "") == "windows"
    local archivePath
    local cmd

    if isWindows then
        --- 拒绝 cmd.exe 双引号内仍会展开或截断命令的字符；允许空格路径
        if installPath:find('[%%!"\r\n%z]') ~= nil then
            error("安装路径包含不支持的字符: " .. installPath)
        end
        archivePath = installPath .. "\\jdtls.bin"
        --- vfox >= 1.0.13 通过 cmd.exe /d /c 原样执行命令；外层加一对引号可避免
        --- cmd.exe 剥掉内层首尾引号，从而安全支持含空格路径。
        --- 必须用 System32 原生 tar：Git 附带的 MSYS tar 会把盘符路径二次转义
        cmd = string.format('""%%SystemRoot%%\\System32\\tar.exe" -xzf "%s" -C "%s""', archivePath, installPath)
    else
        if installPath:find("[\r\n%z]") ~= nil then
            error("安装路径包含不支持的字符: " .. installPath)
        end
        archivePath = installPath .. "/jdtls.bin"
        cmd = string.format("tar -xzf %s -C %s", shellQuote(archivePath), shellQuote(installPath))
    end

    if os.execute(cmd) ~= 0 then
        error("解压失败，请确认系统 tar 可用: " .. cmd)
    end

    os.remove(archivePath)
end
