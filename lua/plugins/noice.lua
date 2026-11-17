return {
  {
    "folke/noice.nvim",
    opts = {
      routes = {
        {
          filter = {
            event = "lsp",
            kind = "progress",
            cond = function(message)
              return message.opts.progress and message.opts.progress.client == "pyright"
            end,
          },
          opts = { skip = true },
        },
      },
    },
  },
}
