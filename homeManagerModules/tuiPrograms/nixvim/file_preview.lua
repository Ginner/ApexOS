local M = {}

local function linked_path()
  if vim.b.wiki then
    local link = vim.fn["wiki#link#get"]()
    if link.url and link.type ~= "word" then
      return vim.fn["wiki#url#resolve"](link.url).path
    end
  end

  -- Use Neovim's gx lookup for Markdown labels, with its filename fallback.
  local target = vim.ui._get_urls()[1]
  if not target or target == "" then
    return
  end
  if vim.startswith(target, "file://") then
    return vim.uri_to_fname(target:match("^[^#]*"))
  elseif target:match("^%a[%w+.-]*:") then
    return
  end
  if vim.bo.filetype == "markdown" then
    target = vim.uri_decode(target:match("^[^#]*"))
    if target == "" then
      return vim.api.nvim_buf_get_name(0)
    end
  end
  target = vim.fs.normalize(target, { expand_env = false })
  if not vim.startswith(target, "/") then
    target = vim.fs.joinpath(vim.fn.expand("%:p:h"), target)
  end
  return target
end

function M.open()
  local path = linked_path()
  local stat = path and vim.uv.fs_stat(path)
  if not stat or stat.type ~= "file" then
    vim.notify("No local file to preview under the cursor")
    return
  end

  local limit = 256 * 1024
  local ok, text = pcall(vim.fn.readblob, path, 0, limit)
  if not ok or text:find("%z") then
    vim.notify("Cannot preview as text: " .. path)
    return
  end
  local lines = vim.split(text:gsub("\r\n", "\n"), "\n", { plain = true })
  if stat.size > limit then
    table.insert(lines, "… (preview limited to 256 KiB)")
  end
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  vim.bo[buf].bufhidden = "wipe"

  local width = math.max(1, math.floor(vim.o.columns * 0.8))
  local height = math.max(1, math.floor(vim.o.lines * 0.6))
  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    row = math.floor((vim.o.lines - height) / 2) - 1,
    col = math.floor((vim.o.columns - width) / 2),
    width = width,
    height = height,
    style = "minimal",
    border = "rounded",
    title = " " .. vim.fs.basename(path) .. " ",
  })
  for _, key in ipairs({ "q", "<Esc>" }) do
    vim.keymap.set("n", key, "<cmd>close<CR>", { buffer = buf, nowait = true })
  end
  vim.wo[win].winhighlight = "NormalFloat:TelescopePreviewNormal,FloatBorder:TelescopePreviewBorder,FloatTitle:TelescopePreviewTitle"
  local ft = vim.filetype.match({ filename = path, buf = buf })
  if ft then
    require("telescope.previewers.utils").highlighter(buf, ft)
  end
end

return M
