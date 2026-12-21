-- Soundminer Workflow action, not a REAPER action.
-- Add this action followed by Soundminer's built-in Embed action.
-- Copy to the Workflows folder inside Soundminer's revealed support folder.
local function setup(prefs)
  return function(metadata)
    local source = tostring(metadata.ixmlTrackLayout or "")
    local labels = {}
    for raw_token in source:gmatch("[^,/]+") do
      local token = raw_token:gsub("%s*%(%d+%)%s*$", ""):gsub("^%s+", ""):gsub("%s+$", "")
      if token ~= "" then labels[#labels + 1] = token end
    end
    if #labels == 0 then return {} end
    local channels = tonumber(metadata.Channels)
    if channels and channels > 0 and channels ~= #labels then
      return {} -- Leave the routing field alone if the names are incomplete.
    end
    local layout = table.concat(labels, "/")
    if metadata.ChannelLayout == layout then return {} end
    return { ChannelLayout = layout }
  end
end

local function buildUI()
  local builder = smbuilder()
  local view = builder:createView('{"text":"POLY iXML to ChannelLayout","bounds":"0,0,parent.width,100"}')
  assert(view, "unable to create workflow view")
  builder:register(view, setup)
  return view
end
return buildUI
