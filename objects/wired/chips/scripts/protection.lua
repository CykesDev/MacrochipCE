-- FORCE FIELD PROTECTION
-- What a protected Macrochip or Remote node lets players do, as
-- "protectedChips" in macrochipce.config says:
--   "edit"   - nothing changes: anyone can edit it, as if unprotected.
--   "view"   - the editor opens view-only: look around, read tooltips and
--              the Manual, and (while the chip is powered on) press its
--              switches and buttons; nothing else can be changed.
--   "refuse" - opening it shows "This Macrochip is under force field
--              protection and can't be edited." (the default).
--   "hidden" - like "refuse", without the message: nothing happens.
-- Admins can always do everything.
--
-- An object counts as protected when ANY tile it stands on is protected,
-- so a chip half inside a protected area is protected. Windows check when
-- they open, so a change of protection counts at once.
--
-- Protected Remote nodes (except for admins, and in "edit"): left out of
-- the node lists and right-click cycling in "hidden", shown greyed out and
-- not selectable in "view" and "refuse". Links made before stay as they
-- are. A scan of a protected chip or node shows no names: checked when
-- its scan text is set, and again whenever a player nearby sees its
-- protection change (see protectionWatch, run by every player).
--
-- A protected chip or node answers a click with an invisible gate window
-- (protectedgate.lua) that decides on the player's side, so a refused
-- player never sees the real window open.

PROTECTION_MODES = {edit = true, view = true, refuse = true, hidden = true}
PROTECTION_DEFAULT = "refuse"
PROTECTED_MESSAGE = {
  chip = "This Macrochip is under force field protection and can't be edited.",
  remote = "This Remote node is under force field protection and can't be edited."
}

-- The protectedChips setting (an unknown value falls back to the default).
function protectionMode()
  if self.protectionModeCache then return self.protectionModeCache end
  local ok, settings = pcall(root.assetJson, "/macrochipce.config")
  local mode = ok and type(settings) == "table" and settings.protectedChips
  if not PROTECTION_MODES[mode] then
    if mode ~= nil and mode ~= false then
      sb.logWarn("[MCE] Unknown protectedChips %s in macrochipce.config, using \"%s\"",
        sb.printJson(mode), PROTECTION_DEFAULT)
    end
    mode = PROTECTION_DEFAULT
  end
  self.protectionModeCache = mode
  return mode
end

-- Whether any of an object's tiles is protected. origin: the object's
-- position; spaces: its tiles, relative to origin (its own tile is always
-- checked).
function spacesProtected(origin, spaces)
  local ox, oy = math.floor(origin[1]), math.floor(origin[2])
  if world.isTileProtected({ox + 0.5, oy + 0.5}) then return true end
  for _, s in ipairs(spaces or {}) do
    if world.isTileProtected({ox + s[1] + 0.5, oy + s[2] + 0.5}) then return true end
  end
  return false
end

-- Server side: whether this object is protected.
function objectProtected()
  return spacesProtected(object.position(), object.spaces())
end

-- Server side: whether a scan of this object should hide its names.
-- Only "refuse" and "hidden" conceal scans; in "view" a scan shows the same
-- details as anywhere else, since the circuit can be looked at anyway.
function scanConcealed()
  local mode = protectionMode()
  return (mode == "refuse" or mode == "hidden") and objectProtected()
end

-- Server side, in onInteraction: the window to answer with: the real one
-- where it is not protected (or in "edit"), else the gate, which decides
-- on the player's side (see protectedgate.lua). kind: "chip" or "remote".
function gatedWindow(kind, window)
  if protectionMode() == "edit" or not objectProtected() then return {"ScriptPane", window} end
  return {"ScriptPane", {
    gui = {gate = {type = "canvas", rect = {0, 0, 1, 1}}},
    scripts = {"/objects/wired/chips/scripts/protectedgate.lua"},
    scriptDelta = 0,
    gate = {kind = kind, window = window}
  }}
end

-- Player side, every couple of seconds (see /scripts/modDefaults.lua):
-- tells the chips and Remote nodes near the player whose protection has
-- changed (or that the player has just come near) to set their scan text
-- again. Sleeping chips run no code of their own, so this is how their
-- scans keep up. The chip or node checks for itself; this is only a nudge.
PROTECTION_WATCH_NAMES = {macrochip = true, minimacrochip = true, megamacrochip = true,
  gigamacrochip = true, remotemacrochip = true, remoteinput = true, remoteoutput = true}
PROTECTION_WATCH_RADIUS = 100
PROTECTION_WATCH_EVERY = 2

-- The background materials behind an object's tiles, as one string.
function wallSignature(pos, spaces)
  local mats = {}
  for i, space in ipairs(spaces or {}) do
    mats[i] = tostring(world.material({pos[1] + space[1], pos[2] + space[2]}, "background"))
  end
  return table.concat(mats, ",")
end
function protectionWatch(dt)
  self.protectionWatch = self.protectionWatch or {timer = 0, seen = {}}
  local w = self.protectionWatch
  w.timer = w.timer - dt
  if w.timer > 0 then return end
  w.timer = PROTECTION_WATCH_EVERY
  -- protection only changes scans in "refuse" and "hidden"
  local mode = protectionMode()
  local concealing = mode == "refuse" or mode == "hidden"
  local here = entity.position()
  local seen = {}
  for _, id in ipairs(world.objectQuery(here, PROTECTION_WATCH_RADIUS) or {}) do
    if PROTECTION_WATCH_NAMES[world.entityName(id)] then
      local pos = world.entityPosition(id)
      local spaces = world.objectSpaces(id)
      local state = ""
      if concealing and pos and spacesProtected(pos, spaces) then state = "protected" end
      -- a camouflaged or invisible object's scan depends on the walls
      -- behind it, so a wall placed or mined there counts as a change too
      if pos and world.getObjectParameter(id, "mceDisguised", false) then
        state = state.."|"..wallSignature(pos, spaces)
      end
      if w.seen[id] ~= state then world.sendEntityMessage(id, "protectionChanged") end
      seen[id] = state
    end
  end
  w.seen = seen
end

-- Client side: whether the object a window was opened from is protected.
function entityProtected(id)
  local pos = world.entityPosition(id)
  if not pos then return false end
  return spacesProtected(pos, world.objectSpaces(id))
end

local function isAdmin()
  local ok, admin = pcall(player.isAdmin)
  return ok and admin == true
end

-- Client side, in a window's init: what this player may do with it:
-- "edit", "view", "refuse" (with the message) or "hidden" (silently).
function windowAccess(id)
  local mode = protectionMode()
  if mode == "edit" or isAdmin() or not entityProtected(id) then return "edit" end
  return mode
end

-- Client side: how a Remote node (by its "x,y" position) shows in node
-- lists and right-click cycling: "normal", "grey" (shown, not selectable)
-- or "hide" (left out). Checked once per window; see remoteAccessReset.
function remoteAccess(pos)
  local mode = protectionMode()
  if mode == "edit" or isAdmin() then return "normal" end
  self.remoteAccessCache = self.remoteAccessCache or {}
  local cached = self.remoteAccessCache[pos]
  if cached then return cached end
  local x, y = tostring(pos):match("([^,]+),([^,]+)")
  x, y = tonumber(x), tonumber(y)
  local result = "normal"
  if x and y and world.isTileProtected({math.floor(x) + 0.5, math.floor(y) + 0.5}) then
    result = mode == "hidden" and "hide" or "grey"
  end
  self.remoteAccessCache[pos] = result
  return result
end

-- Forget cached answers (when the node lists are read again).
function remoteAccessReset()
  self.remoteAccessCache = nil
end
