local TERMINAL = "com.superlogical.terminal"
local SHELLS = { sh = true, bash = true, zsh = true, fish = true, nu = true, dash = true, ksh = true, tcsh = true }

local function busy(block_id)
  local proc = rex.block.call(TERMINAL, "process", { block_id = block_id })
  local name = proc and proc.foreground and proc.foreground.name
  return name ~= nil and not SHELLS[name:gsub("^%-", "")]
end

local function tab_of(block_id)
  for _, w in ipairs(rex.session.view{}.windows) do
    for _, layer in ipairs(w.layers) do
      for _, b in ipairs(layer.blocks) do
        if b.block_id == block_id then return w end
      end
    end
  end
end

local function confirmed(name, title, action, needs_confirm)
  rex.action{
    name  = name,
    title = title,
    run   = function(ctx)
      -- If the check itself fails, ask rather than leave the key dead.
      local ok, needs = pcall(needs_confirm, ctx.block_id)
      if not ok or needs then
        -- "No" comes first so Return on its own keeps the pane open.
        local choice = rex.ui.pick{ title = title .. "?", items = { { id = "no", title = "No" }, { id = "yes", title = "Yes" } } }
        if choice ~= "yes" then return end
      end
      -- The app does the close itself so Undo Close still works.
      rex.client.queue(action)
    end,
  }
end

confirmed("confirm_close", "Close Pane", "client.close", busy)

confirmed("confirm_close_tab", "Close Tab", "client.tab.close", function(block_id)
  local tab = tab_of(block_id)
  for _, layer in ipairs(tab and tab.layers or {}) do
    for _, b in ipairs(layer.blocks) do
      if busy(b.block_id) then return true end
    end
  end
  return false
end)

rex.bind("cmd+w", "confirm_close")
rex.bind("alt+cmd+w", "confirm_close_tab")
