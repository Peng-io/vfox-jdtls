local removed_paths = {}
local orig_remove = os.remove
os.remove = function(path)
    table.insert(removed_paths, path)
    return true
end

local test = require("vfox.test")

local milestones_html = [[
<html><body>
  <a href="/jdtls/milestones/0.57.0">0.57.0</a>
  <a href="/jdtls/milestones/1.0.0">1.0.0</a>
  <a href="/jdtls/milestones/1.61.0">1.61.0</a>
  <a href="/jdtls/milestones/1.61.0/">1.61.0</a>
  <a href="/jdtls/milestones/1.64.0">1.64.0</a>
  <a href="/jdtls/milestones/1.9.0">1.9.0</a>
</body></html>
]]

local plugin = test.load({
    os = "linux",
    arch = "amd64",
    http = function(req)
        assert(req.method == "GET")
        if req.url == "https://download.eclipse.org/jdtls/milestones/" then
            return {
                status_code = 200,
                body = milestones_html,
                headers = {},
            }
        end
        return { status_code = 404, body = "", headers = {} }
    end,
})

local versions = plugin:Available({})
assert(#versions == 4, "expected 4 deduplicated 1.x versions, got " .. #versions)
assert(versions[1].version == "1.64.0", "expected newest version first, got " .. tostring(versions[1].version))
assert(versions[2].version == "1.61.0", "expected 1.61.0 second, got " .. tostring(versions[2].version))
assert(versions[3].version == "1.9.0", "expected 1.9.0 third (numeric sort), got " .. tostring(versions[3].version))
assert(versions[4].version == "1.0.0", "expected 1.0.0 last, got " .. tostring(versions[4].version))
assert(#removed_paths == 0, "plain Available must not remove .available.cache")

plugin:Available({ args = { "--no-cache" } })
assert(#removed_paths == 1, "expected --no-cache to delete .available.cache")
assert(
    removed_paths[1] == RUNTIME.pluginDirPath .. "/.available.cache",
    "unexpected removed cache path: " .. tostring(removed_paths[1])
)

os.remove = orig_remove
