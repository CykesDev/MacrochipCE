-- FORCE FIELD GATE (see protection.lua)
-- A protected Macrochip or Remote node answers an interaction with this
-- invisible window instead of its own. It decides for the player (who may
-- be an admin, which only the player's side can tell): the real window
-- opens (to edit, or view-only), or the player gets the protection message
-- ("refuse") or nothing ("hidden"), and no window ever shows.
--
-- The window's config carries gate = {kind = "chip" or "remote",
-- window = the real window's config}.

require "/objects/wired/chips/scripts/protection.lua"

function init()
  local gate = config.getParameter("gate") or {}
  local source = pane.sourceEntity()
  local access = windowAccess(source)
  if access == "edit" or access == "view" then
    -- the real window checks again, and opens view-only where it should
    player.interact("ScriptPane", gate.window, source)
  else
    if access == "refuse" then
      player.interact("ShowPopup", {message = PROTECTED_MESSAGE[gate.kind] or PROTECTED_MESSAGE.chip})
    end
    -- a chip's editor lock, taken when it was clicked, is let go
    if gate.kind == "chip" then world.sendEntityMessage(source, "editorClosed", player.id()) end
  end
  pane.dismiss()
end
