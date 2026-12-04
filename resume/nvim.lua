-- nvim doesn't report how to resume itself, so detect it and start its persistence.nvim session instead.
rex.set("resume.trust.nvim", {
  command = { "nvim" },
  detect  = true,
  run     = { "nvim", "-c", "lua require('persistence').load()" },
})
