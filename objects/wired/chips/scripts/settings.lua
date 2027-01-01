-- MOD SETTINGS
-- Every setting in /macrochipce.config, with its default and what counts as
-- a valid value. A setting from the file is used only when the file exists,
-- holds that setting, and the value is valid; otherwise the default here is
-- used. So a missing, broken or half-edited macrochipce.config never stops
-- the mod working: it just runs on these defaults. Keep the defaults here in
-- step with the ones written in macrochipce.config.
MCE_SETTINGS_FILE = "/macrochipce.config"

local function oneOf(...)
  local allowed = {}
  for _, value in ipairs({...}) do allowed[value] = true end
  return function(value) return allowed[value] == true end
end

local function inList(list)
  return function(value)
    for _, allowed in ipairs(list) do
      if allowed == value then return true end
    end
    return false
  end
end

local function isBool(value) return type(value) == "boolean" end

local function wholeBetween(low, high)
  return function(value)
    return type(value) == "number" and value == math.floor(value) and value >= low and value <= high
  end
end

MCE_SETTINGS = {
  sleepLevel = {default = "high", valid = oneOf("off", "low", "high")},
  -- as players see it: ticks waited between evaluations
  defaultUpdateDelta = {default = 1, valid = inList({0, 1, 2, 3, 4, 5, 10, 15, 20, 30, 45, 60})},
  defaultRestInterval = {default = 0.25, valid = inList({0, 0.05, 0.1, 0.15, 0.2, 0.25, 0.5, 0.75, 1, 1.5, 2, 3, 5})},
  protectedChips = {default = "refuse", valid = oneOf("edit", "view", "refuse", "hidden")},
  sleepVerify = {default = false, valid = isBool},
  verboseLog = {default = false, valid = isBool},
  fixedChaosSeed = {default = false, valid = isBool},
  subcircuitTableBits = {default = 16, valid = wholeBetween(4, 16)},
  subcircuitStorageKB = {default = 64, valid = function(value) return type(value) == "number" and value >= 1 end},
  subcircuitTraceLog = {default = false, valid = isBool},
  -- the two switches configs used before sleepLevel existed (see mceSleepLevel)
  timedSleep = {valid = isBool},
  sleepEnabled = {valid = isBool}
}

-- The file's settings (an empty table if it's missing or unreadable), read
-- once per script.
function mceSettingsFile()
  if MCE_SETTINGS_READ == nil then
    local ok, settings = pcall(root.assetJson, MCE_SETTINGS_FILE)
    MCE_SETTINGS_READ = ok and type(settings) == "table" and settings or false
  end
  return MCE_SETTINGS_READ or {}
end

-- A setting's value from the file if it's there and valid, else nil. An
-- invalid value is reported once in starbound.log.
function mceSettingGiven(name)
  local value = mceSettingsFile()[name]
  if value == nil then return nil end
  local spec = MCE_SETTINGS[name]
  if spec and spec.valid and not spec.valid(value) then
    MCE_SETTINGS_WARNED = MCE_SETTINGS_WARNED or {}
    if not MCE_SETTINGS_WARNED[name] then
      MCE_SETTINGS_WARNED[name] = true
      sb.logWarn("[MCE] %s in macrochipce.config can't be %s; using %s", name, sb.printJson(value),
        sb.printJson(spec.default))
    end
    return nil
  end
  return value
end

-- A setting: the file's value if it's there and valid, else its default
-- (fallback only for a name with no default here).
function mceSetting(name, fallback)
  local value = mceSettingGiven(name)
  if value ~= nil then return value end
  local spec = MCE_SETTINGS[name]
  if spec and spec.default ~= nil then return spec.default end
  return fallback
end

-- Every setting with a default, as the chip uses them (sent to its editor,
-- so the editor works to the server's settings).
function mceAllSettings()
  local all = {}
  for name, spec in pairs(MCE_SETTINGS) do
    if spec.default ~= nil then all[name] = mceSetting(name) end
  end
  all.sleepLevel = mceSleepLevel()
  return all
end

-- The sleep level. Configs from before sleepLevel existed used two switches,
-- sleepEnabled (now "low") and timedSleep (now "high"); both off asked for
-- the original behaviour ("off").
function mceSleepLevel()
  local level = mceSettingGiven("sleepLevel")
  if level then return level end
  local timed, enabled = mceSettingGiven("timedSleep"), mceSettingGiven("sleepEnabled")
  if timed then return "high" end
  if enabled then return "low" end
  if timed == false or enabled == false then return "off" end
  return MCE_SETTINGS.sleepLevel.default
end
