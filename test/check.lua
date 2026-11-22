-- Usage: luajit test/check.lua gamedata/scripts/zz_ultrawide_grid_fix.script
-- Every item grid must fit its window at every aspect ratio: the columns SetGridSpecs counts, placed the way
-- utils_ui's UICellItem:Set places them (41*ratio icon + unscaled 2-unit gap), may not pass the scroll width,
-- and one more column must not fit either (no needlessly empty strip). GAMMA's original count fails at 21:9.
local mine = arg[1]
local resolutions = {{1280,1024},{1024,768},{1920,1200},{1920,1080},{2560,1080},{3440,1440},{3840,1600},{5120,1440}}
local widths = {212, 342, 370, 606}
local size, line = 41, 2
for _, r in ipairs(resolutions) do
  local env = setmetatable({
    utils_xml = {screen_ratio = function() return (1024/768) / (r[1]/r[2]) end},
    utils_ui = {UICellContainer = {}},
  }, {__index = _G})
  local f = assert(loadfile(mine)); setfenv(f, env); f()
  local ratio = env.utils_xml.screen_ratio()
  for _, w in ipairs(widths) do
    local cc = {grid_size = size, grid_line = line, scroll = {GetWidth = function() return w end}}
    env.utils_ui.UICellContainer.SetGridSpecs(cc)
    local pitch = size * ratio + line
    assert(cc.cols * pitch <= w, ("%dx%d width %d: %d columns overflow"):format(r[1], r[2], w, cc.cols))
    assert((cc.cols + 1) * pitch > w, ("%dx%d width %d: room for one more column"):format(r[1], r[2], w))
  end
end
print("ok: grids fit at 5:4 through 32:9")
