local function table_row()
  -- Treesitter can mistake a newly inserted empty row for a delimiter.
  local row = vim.fn.line(".")
  local first, last = unpack(vim.fn["table#parse#FindTableRange"](row))
  if first < 1 or first == last or row == first + 1 then
    return
  end
  if vim.fn["table#parse#ParseLine"](first + 1, {})[4] == "separator" then
    return row == first and "header" or "body"
  end
end

-- Insert directly: table.vim's InsertRow can overwrite the final Markdown row.
local function insert_row(below)
  local kind = table_row()
  if not kind then
    vim.notify("Place the cursor in a Markdown table cell", vim.log.levels.WARN)
    return
  end
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  local line = vim.api.nvim_get_current_line()
  local pipes = vim.fn["table#parse#ParseLine"](row, {})[3]
  if #pipes < 2 then
    vim.notify("Cannot determine table columns", vim.log.levels.WARN)
    return
  end

  -- Use byte offsets for the cursor, but screen widths for padding.
  local blank = line:sub(1, pipes[1][2])
  local target = #blank + 1
  for i = 1, #pipes - 1 do
    local left, right = pipes[i][2], pipes[i + 1][1]
    if col >= left then
      target = #blank + 1
    end
    local width = vim.fn.strdisplaywidth(line:sub(left + 1, right))
    blank = blank .. string.rep(" ", math.max(2, width)) .. "|"
  end
  -- Keep the header and delimiter together.
  if kind == "header" then
    row = row + 1
  elseif not below then
    row = row - 1
  end
  vim.api.nvim_buf_set_lines(0, row, row, false, { blank })
  vim.api.nvim_win_set_cursor(0, { row + 1, target })
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = "markdown",
  callback = function(event)
    local function map(mode, key, action, desc)
      vim.keymap.set(mode, key, action, { buffer = event.buf, desc = desc })
    end
    for key, action in pairs({
      a = "Align", t = "Complete", e = "EditCell",
      R = "DeleteRow", c = "InsertCol", C = "DeleteCol",
    }) do
      map("n", "<leader>dt" .. key, "<cmd>Table " .. action .. "<CR>", "Table: " .. action)
    end

    local function contextual(mode, key, action, desc)
      vim.keymap.set(mode, key, function()
        return table_row() and action or key
      end, { buffer = event.buf, expr = true, desc = desc })
    end
    map("n", "<leader>dtr", function() insert_row(false) end, "Table: insert row above")
    map("i", "<Plug>(markdown-continue-row)", function() insert_row(true) end, "Insert continuation row")
    contextual("i", "<S-CR>", "<Plug>(markdown-continue-row)", "Continue table in same column")
    contextual({ "n", "x" }, "<Tab>", "<Plug>(table_next)", "Next table cell")
    contextual({ "n", "x" }, "<S-Tab>", "<Plug>(table_prev)", "Previous table cell")
    contextual({ "o", "x" }, "ic", "<Plug>(table_inner_cell_textobj)", "Inside table cell")
    contextual({ "o", "x" }, "ir", "<Plug>(table_inner_row_textobj)", "Inside table row")
  end,
})
