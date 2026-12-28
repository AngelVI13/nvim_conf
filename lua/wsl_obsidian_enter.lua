local function web_url()
  local _, _, _, ref = require("obsidian.api").cursor_link()
  if ref then
    if not ref.embed and ref.target:lower():match("^https?://") then
      return ref.target
    end
    return
  end

  -- Obsidian's parser handles Markdown and wiki links, but not bare URLs.
  local line = vim.api.nvim_get_current_line()
  local col = vim.fn.col(".")
  for start, url in line:gmatch([[()%f[%a]([Hh][Tt][Tt][Pp][Ss]?://[^%s<>"`]+)]]) do
    url = url:gsub("[.,;:!]+$", "")
    while url:match("[%)%]]$") and not url:match("%b()$") and not url:match("%b[]$") do
      url = url:sub(1, -2)
    end
    if col >= start and col < start + #url then
      return url
    end
  end
end

return function()
  local url = web_url()
  if not url then
    return require("obsidian.actions").smart_action()
  end
  vim.schedule(function() require("wsl_open_uri")(url) end)
  return ""
end
