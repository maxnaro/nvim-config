-- Live-reloading HTML preview served from Neovim (pure Lua, no npm needed).
-- :LivePreview start opens the current file; edits reload the browser tab.
local function browser()
  if vim.fn.has("wsl") ~= 1 then
    return "default"
  end

  -- WSL often lacks wslview/explorer.exe on PATH, so hand the URL to Windows
  -- directly. rundll32 avoids cmd.exe's metacharacter and UNC-cwd quirks.
  -- live-preview runs this through `sh -c` with the URL appended.
  local rundll32 = vim.fn.exepath("rundll32.exe")
  if rundll32 == "" then
    rundll32 = "/mnt/c/Windows/System32/rundll32.exe"
  end
  return vim.fn.shellescape(rundll32) .. " url.dll,FileProtocolHandler"
end

-- Serve from the working directory so root-relative asset paths resolve, but
-- fall back to the file's own directory when the file lives outside it.
local function start()
  local file = vim.fs.normalize(vim.api.nvim_buf_get_name(0))
  local cwd = vim.fs.normalize(vim.uv.cwd() or "")
  local inside = file:sub(1, #cwd + 1) == cwd .. "/"
  require("livepreview.config").set({ dynamic_root = not inside })
  vim.cmd("LivePreview start")
end

return {
  {
    "brianhuster/live-preview.nvim",
    cmd = "LivePreview",
    keys = {
      { "<leader>cp", start, ft = { "html", "svg" }, desc = "Live Preview" },
      { "<leader>cP", "<cmd>LivePreview close<cr>", ft = { "html", "svg" }, desc = "Live Preview Close" },
    },
    opts = function()
      return {
        browser = browser(),
        picker = "snacks.picker",
      }
    end,
    config = function(_, opts)
      require("livepreview.config").set(opts)
    end,
  },
}
