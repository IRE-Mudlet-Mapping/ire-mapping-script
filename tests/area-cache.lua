-- A map loaded after the mapper started must reach its area cache, as Mudlet's loadMap() raises sysMapLoaded.
local messages = {}
mmp = {echo=function(message) messages[#messages+1]=tostring(message) end, clearpathcache=function() end}
local areas = {Ashtan=1}
function getAreaTable()
  local copy = {}
  for name, id in pairs(areas) do copy[name] = id end
  return copy
end
dofile(arg[1])
local handlers = {}
for _, handler in ipairs(testHandlers) do
  handlers[handler[1]] = handlers[handler[1]] or {}
  table.insert(handlers[handler[1]], handler[2])
end
function raiseEvent(event, ...)
  for _, name in ipairs(handlers[event] or {}) do
    local fn = _G
    for part in name:gmatch('[^.]+') do fn = fn[part] end
    fn(event, ...)
  end
end
local walkedTo
mmp.getAreaBorders = function(area) return {[area * 10] = true} end
mmp.getShortestOfMultipleRooms = function(rooms) return rooms[1], false, 1 end
mmp.gotoRoom = function(room) walkedTo = room end

mmp.regenerateAreas()
assert(mmp.areatabler[1] == 'Ashtan', 'mmp.regenerateAreas did not fill mmp.areatabler')
-- A crowdmap download replaces the map with loadMap(), which raises sysMapLoaded once the map is in
areas = {["Tasur'ke (Port)"]=7, ["Tasur'ke"]=8}
raiseEvent('sysMapLoaded')
assert(mmp.areatabler[7] == "Tasur'ke (Port)" and mmp.areatabler[8] == "Tasur'ke" and mmp.areatabler[1] == nil,
  'sysMapLoaded did not rebuild mmp.areatabler')
mmp.gotoAreaID(7)
assert(walkedTo == 70, table.concat(messages, '\n'))
-- A Mudlet from before sysMapLoaded raises nothing on loadMap(): the mapper's own loads then raise mmapper updated map
areas = {Mhaldor=9}
raiseEvent('mmapper updated map')
assert(mmp.areatabler[9] == 'Mhaldor' and mmp.areatabler[7] == nil, 'mmapper updated map did not rebuild mmp.areatabler')
print('Area cache regressions passed')
