local test = require("vfox.test")

local sha_61 = "338e7e73d61836651ba2453919a0d34fa763eb4e7c03342092309bffb8934c64"
local sha_64 = "3621cbc4649c676873676bfde8bcf07bf3ed08da19e04bd98ab8aff5debdf6fd"

local plugin = test.load({
    os = "windows",
    arch = "amd64",
    http = function(req)
        local url = req.url
        if url == "https://download.eclipse.org/jdtls/milestones/" then
            return {
                status_code = 200,
                body = '<a href="/jdtls/milestones/1.60.0">1.60.0</a>'
                    .. '<a href="/jdtls/milestones/1.61.0">1.61.0</a>'
                    .. '<a href="/jdtls/milestones/1.64.0">1.64.0</a>',
                headers = {},
            }
        end
        if url == "https://download.eclipse.org/jdtls/milestones/1.64.0/latest.txt" then
            return {
                status_code = 200,
                body = "jdt-language-server-1.64.0-202612071418.tar.gz\n",
                headers = {},
            }
        end
        if
            url
            == "https://download.eclipse.org/jdtls/milestones/1.64.0/"
                .. "jdt-language-server-1.64.0-202612071418.tar.gz.sha256"
        then
            return { status_code = 200, body = sha_64 .. "\n", headers = {} }
        end
        -- 1.61.0 simulates missing latest.txt and directory page fallback
        if url == "https://download.eclipse.org/jdtls/milestones/1.61.0/latest.txt" then
            return { status_code = 404, body = "", headers = {} }
        end
        if url == "https://download.eclipse.org/jdtls/milestones/1.61.0/" then
            return {
                status_code = 200,
                body = '<a href="jdt-language-server-1.61.0-202609031315.tar.gz">tarball</a>',
                headers = {},
            }
        end
        if
            url
            == "https://download.eclipse.org/jdtls/milestones/1.61.0/"
                .. "jdt-language-server-1.61.0-202609031315.tar.gz.sha256"
        then
            return { status_code = 200, body = string.upper(sha_61) .. "  file.tar.gz\n", headers = {} }
        end
        -- 1.60.0 simulates invalid/truncated sha256 response
        if url == "https://download.eclipse.org/jdtls/milestones/1.60.0/latest.txt" then
            return {
                status_code = 200,
                body = "jdt-language-server-1.60.0-202608010000.tar.gz\n",
                headers = {},
            }
        end
        if
            url
            == "https://download.eclipse.org/jdtls/milestones/1.60.0/"
                .. "jdt-language-server-1.60.0-202608010000.tar.gz.sha256"
        then
            return { status_code = 200, body = "<html>404</html>", headers = {} }
        end
        return { status_code = 404, body = "", headers = {} }
    end,
})

local latest = plugin:PreInstall({ version = "latest" })
assert(latest.version == "1.64.0", "expected latest to resolve to 1.64.0, got " .. tostring(latest.version))
assert(
    latest.url
        == "https://download.eclipse.org/jdtls/milestones/1.64.0/"
            .. "jdt-language-server-1.64.0-202612071418.tar.gz#/jdtls.bin"
)
assert(latest.sha256 == sha_64)

local fallback = plugin:PreInstall({ version = "1.61.0" })
assert(fallback.version == "1.61.0")
assert(
    fallback.url
        == "https://download.eclipse.org/jdtls/milestones/1.61.0/"
            .. "jdt-language-server-1.61.0-202609031315.tar.gz#/jdtls.bin"
)
assert(fallback.sha256 == sha_61)

local ok_bad_sha = pcall(function()
    plugin:PreInstall({ version = "1.60.0" })
end)
assert(not ok_bad_sha, "expected invalid sha256 to abort PreInstall")

local ok_old_ver = pcall(function()
    plugin:PreInstall({ version = "0.57.0" })
end)
assert(not ok_old_ver, "expected 0.x version to be rejected")

local ok_traversal = pcall(function()
    plugin:PreInstall({ version = "1.61.0/../etc" })
end)
assert(not ok_traversal, "expected path traversal version to be rejected")
