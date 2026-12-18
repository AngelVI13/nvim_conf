-- Stream PNG bytes instead of giving PowerShell a Linux path or the editor's TTY.
local read_image = [[
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
$image = [Windows.Forms.Clipboard]::GetImage()
if ($null -eq $image) { exit 2 }
$image.Save([Console]::OpenStandardOutput(), [Drawing.Imaging.ImageFormat]::Png)
]]

return function(data)
  local api = require("obsidian.api")
  local log = require("obsidian.log")
  local opts = Obsidian.opts.attachments
  if vim.fn.executable("powershell.exe") ~= 1 then
    return log.err("Windows PowerShell is not available in the WSL PATH")
  end
  local result = vim.system({
    "powershell.exe", "-NoProfile", "-NonInteractive", "-STA", "-Command", read_image,
  }):wait(10000)
  if result.code == 2 then
    return log.warn("No image on the Windows clipboard")
  end
  if result.code ~= 0 or not vim.startswith(result.stdout, "\137PNG\r\n\26\n") then
    local reason = vim.trim(result.stderr):match("[^\r\n]+")
    return log.err("Could not read clipboard image: %s", reason or ("PowerShell exit " .. result.code))
  end

  local name = vim.trim(data.args)
  if name == "" then
    name = opts.img_name_func()
    if opts.confirm_img_paste or not name then
      name = api.input("Enter file name: ", { default = name, completion = "file" })
    end
  end
  if not name or name == "" then
    return log.warn("Paste aborted")
  end
  if name:find('[<>:"/\\|?*%c]') or require("obsidian.util").contains_invalid_characters(name) then
    return log.err("Enter a valid image filename without a directory or Obsidian link characters")
  end
  if not name:find("%.") then
    name = name .. ".png"
  elseif not name:lower():match("^.+%.png$") then
    return log.err("Clipboard images must use the .png extension")
  end

  local path = api.resolve_attachment_path(name)
  if opts.confirm_img_paste and api.confirm("Save image to '" .. path .. "'?") ~= "Yes" then
    return log.warn("Paste aborted")
  end
  vim.fn.mkdir(vim.fs.dirname(path), "p")
  local fd, err = vim.uv.fs_open(path, "wx", 420)
  if not fd then
    return log.err("Cannot create image: %s", err)
  end
  local written, write_err = vim.uv.fs_write(fd, result.stdout, 0)
  local closed, close_err = vim.uv.fs_close(fd)
  if written ~= #result.stdout or not closed then
    local _, remove_err = vim.uv.fs_unlink(path)
    return log.err("Could not save image: %s", remove_err or write_err or close_err or "incomplete write")
  end
  local link = opts.img_text_func(require("obsidian.path").new(path))
  vim.api.nvim_put({ link }, "c", true, false)
end
