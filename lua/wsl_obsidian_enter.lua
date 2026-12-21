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
  vim.schedule(function()
    if vim.fn.executable("powershell.exe") ~= 1 then
      return vim.notify("Cannot open web link: powershell.exe is missing from the WSL PATH", vim.log.levels.ERROR)
    end
    -- Pass the URL as data, not PowerShell code, so query strings stay intact.
    vim.system({
      "powershell.exe", "-NoProfile", "-NonInteractive", "-Command",
      "[Console]::InputEncoding = [Text.Encoding]::UTF8; Start-Process -ErrorAction Stop -FilePath ([Console]::In.ReadToEnd())",
    }, { stdin = url, text = true }, vim.schedule_wrap(function(result)
      if result.code ~= 0 then
        local reason = vim.trim(result.stderr):match("[^\r\n]+")
        vim.notify("Cannot open web link: " .. (reason or "PowerShell exit " .. result.code), vim.log.levels.ERROR)
      end
    end))
  end)
  return ""
end
