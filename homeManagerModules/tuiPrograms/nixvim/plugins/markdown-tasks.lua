local M = {}

local next_state = {
  [" "] = "/",
  ["/"] = "x",
  x = "-",
  X = "-",
  ["-"] = " ",
  w = " ",
}

local function parse_item(text, indented)
  local marker, body = text:match("^([-+*][ \t]+)(.*)$")
  if not marker then
    marker, body = text:match("^(%d+[.)][ \t]+)(.*)$")
  end
  if not marker and indented then
    marker, body = text:match("^(%d[%d.]*%.%d+%.?[ \t]+)(.*)$")
  end
  return marker, body or text
end

local function checkbox(body)
  local state, rest = body:match("^%[(.)%](.*)$")
  if state and (rest == "" or rest:match("^[ \t]")) then
    return state
  end
end

local function summary(children)
  local state = children[1].state:lower():gsub("w", "-")
  for index = 2, #children do
    if children[index].state:lower():gsub("w", "-") ~= state then
      return "/"
    end
  end
  return state
end

function M.toggle(buf, first, last)
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  local stack, tasks = {}, {}
  local fence

  for row, line in ipairs(lines) do
    local indent, text = line:match("^([ \t]*)(.*)$")
    local code_fence, after_fence = text:match("^(```+)(.*)$")
    if not code_fence then
      code_fence, after_fence = text:match("^(~~~+)(.*)$")
    end
    if fence then
      if code_fence and vim.startswith(code_fence, fence) and not after_fence:find("%S") then
        fence = nil
      end
    else
      local marker, body = parse_item(text, #indent > 0)
      local state = marker and checkbox(body)
      local selected = first <= row and row <= last
      local width = vim.fn.indent(row)

      -- Blank lines and indented continuation text can sit within a list item.
      if marker or text ~= "" then
        while #stack > 0 and stack[#stack].width >= width do
          table.remove(stack)
        end
      end

      if code_fence then
        fence = code_fence
      elseif next_state[state] or (selected and not state and (marker or text ~= "" or first == last)) then
        local parent = stack[#stack]
        local task = {
          row = row,
          width = width,
          column = #indent + #(marker or ""),
          add_bullet = not marker,
          old = state,
          state = state or " ",
          children = {},
          inherited = parent and parent.inherited,
        }
        if selected and state then
          task.inherited = next_state[state]
        end
        task.state = task.inherited or task.state
        if parent then
          table.insert(parent.children, task)
        end
        table.insert(stack, task)
        table.insert(tasks, task)
      end
    end
  end

  -- Resolve summaries from the leaves upwards after all selected tasks have cycled.
  for index = #tasks, 1, -1 do
    local task = tasks[index]
    if #task.children > 0 then
      for _, child in ipairs(task.children) do
        if child.changed then
          task.state = summary(task.children)
          break
        end
      end
    end
    task.changed = task.state ~= task.old
  end

  local edited = false
  for _, task in ipairs(tasks) do
    if task.changed then
      if edited then
        vim.cmd.undojoin()
      end
      local start_column = task.column
      local end_column = start_column
      local replacement = (task.add_bullet and "- " or "") .. "[" .. task.state .. "] "
      if task.old then
        start_column = start_column + 1
        end_column = start_column + 1
        replacement = task.state
      end
      vim.api.nvim_buf_set_text(buf, task.row - 1, start_column, task.row - 1, end_column, { replacement })
      edited = true
    end
  end
end

return M
