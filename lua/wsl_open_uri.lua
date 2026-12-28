return function(uri, on_complete)
  if vim.fn.executable("powershell.exe") ~= 1 then
    if on_complete then on_complete(false) end
    return vim.notify("Cannot open link: powershell.exe is missing from the WSL PATH", vim.log.levels.ERROR)
  end
  -- Pass the URI as data, not PowerShell code, so query strings stay intact.
  vim.system({
    "powershell.exe", "-NoProfile", "-NonInteractive", "-Command",
    "[Console]::InputEncoding = [Text.Encoding]::UTF8; Start-Process -ErrorAction Stop -FilePath ([Console]::In.ReadToEnd())",
  }, { stdin = uri, text = true }, vim.schedule_wrap(function(result)
    if result.code ~= 0 then
      local reason = vim.trim(result.stderr):match("[^\r\n]+")
      vim.notify("Cannot open link: " .. (reason or "PowerShell exit " .. result.code), vim.log.levels.ERROR)
    end
    if on_complete then on_complete(result.code == 0) end
  end))
end
