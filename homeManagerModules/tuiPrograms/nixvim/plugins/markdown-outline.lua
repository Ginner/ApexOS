local M = {}

local function item_at(row)
  local line = vim.fn.getline(row)
  local indent, number, tail = line:match("^([ \t]*)(%d[%d.]*)(.*)$")
  if not number or (tail ~= "" and not tail:match("^[ \t]")) or number:find("..", 1, true) then
    return
  end
  if not (number:match("%.$") or (#indent > 0 and number:find(".", 1, true))) then
    return
  end
  return { indent = indent, width = vim.fn.indent(row), number = number, tail = tail }
end

local function in_fenced_code(row, column)
  local ok, node = pcall(vim.treesitter.get_node, { pos = { row - 1, column }, ignore_injections = true })
  while ok and node do
    if node:type() == "fenced_code_block" then
      return true
    end
    node = node:parent()
  end
  return false
end

function M.shift(direction)
  local row, column = unpack(vim.api.nvim_win_get_cursor(0))
  local current = item_at(row)
  if not current or in_fenced_code(row, #current.indent) then
    return false
  end

  local first, last = row, row
  while item_at(first - 1) do
    first = first - 1
  end
  while item_at(last + 1) do
    last = last + 1
  end

  -- Indent beneath the previous sibling, or outdent to the parent's level.
  local previous = row - 1
  local anchor = item_at(previous)
  local function is_deeper(candidate)
    return candidate.width > current.width or (direction == -1 and candidate.width == current.width)
  end
  while previous >= first and is_deeper(anchor) do
    previous = previous - 1
    anchor = item_at(previous)
  end
  if not anchor or (direction == 1 and anchor.width ~= current.width) then
    return false
  end

  local target_indent = anchor.width + (direction == 1 and vim.fn.shiftwidth() or 0)
  local delta = target_indent - current.width
  local subtree_end = row
  while subtree_end < last and item_at(subtree_end + 1).width > current.width do
    subtree_end = subtree_end + 1
  end

  local replacement = {}
  local stack = {}
  local cursor_column = column
  for index = first, last do
    local item = item_at(index)
    if index >= row and index <= subtree_end then
      item.width = item.width + delta
      item.indent = string.rep(" ", item.width)
    end
    while #stack > 0 and stack[#stack].indent > item.width do
      table.remove(stack)
    end
    if #stack > 0 and stack[#stack].indent == item.width then
      stack[#stack].number = stack[#stack].number + 1
    else
      local start = index == first and tonumber(item.number:match("^%d+")) or 1
      table.insert(stack, { indent = item.width, number = start })
    end

    local numbers = vim.tbl_map(function(level) return tostring(level.number) end, stack)
    local marker = table.concat(numbers, ".") .. (#numbers == 1 and "." or "")
    local prefix = item.indent .. marker
    table.insert(replacement, prefix .. item.tail)
    if index == row then
      local original_prefix = #current.indent + #current.number
      cursor_column = column >= original_prefix and #prefix + column - original_prefix
          or math.max(#item.indent, math.min(column + #item.indent - #current.indent, #prefix - 1))
    end
  end

  vim.api.nvim_buf_set_lines(0, first - 1, last, false, replacement)
  vim.api.nvim_win_set_cursor(0, { row, cursor_column })
  return true
end

return M
