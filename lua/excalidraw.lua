local M = {}
local vault
local versions = {}

function M.is_drawing(path)
  return vault and vim.endswith(path, ".excalidraw.md")
    and vim.startswith(vim.fn.fnamemodify(path, ":p"), vault .. "/")
end

function M.preview(path, buf)
  local png = vim.fn.fnamemodify(path, ":p:r") .. ".png"
  local stat = vim.uv.fs_stat(png)
  if not stat or not vim.env.KITTY_WINDOW_ID then
    local message = stat and "Open in Kitty for image previews" or "Save this drawing in Obsidian to generate its preview"
    vim.bo[buf].modifiable = true
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "Excalidraw", "", message })
    return
  end

  -- Snacks caches images by filename, but Excalidraw overwrites the same PNG.
  if not vim.deep_equal(versions[png], stat.mtime) then
    if versions[png] then Snacks.image.image.clear() end
    local info = Snacks.image.convert.convert({ src = png }):tmpfile("png.info")
    if vim.fn.getftime(info) <= stat.mtime.sec and vim.fn.filereadable(info) == 1 then
      local ok, err = vim.uv.fs_unlink(info)
      if not ok then vim.notify(err, vim.log.levels.WARN) end
    end
    versions[png] = stat.mtime
  end
  Snacks.image.buf.attach(buf, { src = png })
end

function M.setup(root)
  vault = root
  -- Quick Switch builds scratch previews instead of using Telescope's file previewer.
  local picker = require("obsidian.picker.util")
  local preview_path = picker.preview_path
  picker.preview_path = function(path)
    if not M.is_drawing(tostring(path)) then
      return preview_path(path)
    end
    local buf = vim.api.nvim_create_buf(false, true)
    vim.bo[buf].bufhidden = "wipe"
    M.preview(tostring(path), buf)
    return { buf = buf }
  end

  vim.api.nvim_create_autocmd("BufEnter", {
    group = vim.api.nvim_create_augroup("OpenExcalidraw", { clear = true }),
    pattern = "*.excalidraw.md",
    callback = function(ev)
      local buf = ev.buf
      if not M.is_drawing(ev.file) or vim.fn.filereadable(ev.file) == 0
        or vim.bo[buf].buftype ~= "" or vim.bo[buf].modified or vim.b[buf].opening_drawing then
        return
      end
      local relative = vim.fs.relpath(vault, ev.file)
      local uri = "obsidian://open?vault=" .. vim.uri_encode(vim.fs.basename(vault))
        .. "&file=" .. vim.uri_encode(relative)
      local previous = vim.fn.bufnr("#")
      vim.b[buf].opening_drawing = true
      require("wsl_open_uri")(uri, function(opened)
        if not vim.api.nvim_buf_is_valid(buf) then return end
        vim.b[buf].opening_drawing = nil
        if not opened or vim.bo[buf].modified then return end
        if vim.api.nvim_get_current_buf() == buf and previous > 0 and vim.api.nvim_buf_is_loaded(previous)
          and not M.is_drawing(vim.api.nvim_buf_get_name(previous)) then
          vim.api.nvim_set_current_buf(previous)
        end
        if vim.api.nvim_buf_is_valid(buf) then vim.api.nvim_buf_delete(buf, {}) end
      end)
    end,
  })
end

return M
