-- Pi beside nvim: tells Pi's rex-nvim-remote extension which nvim to attach to, by pid; Pi finds
-- its socket. Needs nothing from nvim: sidekick's agents already know theirs.
local TERMINAL = "com.superlogical.terminal"

local function nvim_pid(block_id)
  local proc = rex.block.call(TERMINAL, "process", { block_id = block_id })
  local fg = proc and proc.foreground
  if fg and (fg.name or ""):find("nvim", 1, true) then return fg.pid end
end

-- The nvim pane a sidekick agent belongs to, while nvim still runs there.
local function owner(block_id)
  local res = rex.invoke("agent_list")
  for _, a in ipairs(res and res.agents or {}) do
    if a.block_id == block_id then return a.owner end
  end
end

-- Else the first nvim in the same tab, for a Pi you split and started yourself.
local function beside(block_id)
  local view, err = rex.session.view{}
  if err ~= nil then error(err, 0) end
  for _, w in ipairs(view.windows) do
    local ids, here = {}, false
    for _, layer in ipairs(w.layers) do
      for _, b in ipairs(layer.blocks) do
        ids[#ids + 1] = b.block_id
        here = here or b.block_id == block_id
      end
    end
    if here then
      for _, id in ipairs(ids) do
        local pid = id ~= block_id and nvim_pid(id)
        if pid then return pid end
      end
      return
    end
  end
end

rex.action{
  name  = "pi_nvim",
  title = "Pi's Neovim",
  run   = function(ctx)
    local pane = owner(ctx.block_id)
    return { pid = pane and nvim_pid(pane) or beside(ctx.block_id) }
  end,
}
