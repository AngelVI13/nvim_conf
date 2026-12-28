local function colors()
  local palette = require("gruber-darker.palette")
  local background = { bg = palette["bg+1"]:to_string() }
  vim.api.nvim_set_hl(0, "RenderMarkdownCode", background)
  vim.api.nvim_set_hl(0, "RenderMarkdownHeadingBg", background)
  vim.api.nvim_set_hl(0, "RenderMarkdownInlineHighlight", { bg = "#564a21" })
end

vim.api.nvim_create_autocmd("ColorScheme", { pattern = "gruber-darker", callback = colors })
colors()

return {
  render_modes = true,
  anti_conceal = { enabled = false },
  on = {
    attach = function(ctx)
      vim.keymap.set("n", "<leader>dm", "<cmd>RenderMarkdown buf_toggle<CR>", {
        buffer = ctx.buf, desc = "Toggle Markdown rendering",
      })
    end,
  },
  heading = {
    backgrounds = { "RenderMarkdownHeadingBg" },
    foregrounds = { "GruberDarkerYellowBold", "GruberDarkerNiagara", "GruberDarkerWisteria" },
  },
  sign = { enabled = false },
  pipe_table = {
    wrap = true,
    head = "GruberDarkerYellowBold",
    row = "GruberDarkerDarkNiagara",
  },
  checkbox = {
    unchecked = { highlight = "GruberDarkerQuartz" },
    checked = { highlight = "GruberDarkerGreen" },
    custom = {
      progress = { raw = "[~]", rendered = "󰰱 ", highlight = "GruberDarkerYellow" },
      important = { raw = "[!]", rendered = "󰀪 ", highlight = "GruberDarkerRed" },
      forwarded = { raw = "[>]", rendered = " ", highlight = "GruberDarkerNiagara" },
    },
  },
  link = {
    -- Snacks.image handles inline previews in Kitty.
    image = "",
    image_custom = false,
    highlight = "GruberDarkerQuartz",
    wiki = { highlight = "GruberDarkerNiagara" },
  },
  latex = { enabled = false },
}
