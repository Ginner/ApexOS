local buf = vim.api.nvim_get_current_buf()

vim.opt_local.expandtab = true
vim.opt_local.tabstop = 2
vim.opt_local.softtabstop = 2
vim.opt_local.shiftwidth = 2

local function map(mode, key, action, desc)
  vim.keymap.set(mode, key, action, { buffer = buf, silent = true, desc = desc })
end

for _, style in ipairs({
  { key = "<leader>i", name = "italic", desc = "Italicize Markdown text" },
  { key = "<leader>s", name = "strike", desc = "Strike through Markdown text" },
  { key = "<leader>b", name = "bold", desc = "Bold Markdown text" },
}) do
  map("n", style.key, "<Plug>(mkdx-text-" .. style.name .. "-n)", style.desc)
  map("x", style.key, "<Plug>(mkdx-text-" .. style.name .. "-v)", style.desc)
end

map("i", "<CR>", "<Plug>(mkdx-enter)", "Continue Markdown list")
map("i", "<S-CR>", "<Plug>(mkdx-shift-enter)", "Continue list item on a new line")
map("n", "o", "<Plug>(mkdx-o)", "Open a line below and continue Markdown list")
map("n", "O", "<Plug>(mkdx-shift-o)", "Open a line above and continue Markdown list")
local function indent(direction, fallback)
  return function()
    if not require("apex.markdown-outline").shift(direction) then
      vim.api.nvim_feedkeys(vim.keycode(fallback), "mi", false)
    end
  end
end

map("n", ">>", indent(1, "<Plug>(mkdx-indent)"), "Indent Markdown list item")
map("n", "<<", indent(-1, "<Plug>(mkdx-unindent)"), "Unindent Markdown list item")
map("i", "<C-t>", indent(1, "<Plug>(mkdx-indent-insert)"), "Indent Markdown list item")
map("i", "<C-d>", indent(-1, "<Plug>(mkdx-unindent-insert)"), "Unindent Markdown list item")

local next_state = {
  [" "] = "/",
  ["/"] = "x",
  x = "-",
  X = "-",
  ["-"] = " ",
  w = " ",
}

vim.api.nvim_buf_create_user_command(buf, "MarkdownToggleTask", function(args)
  local lines = vim.api.nvim_buf_get_lines(buf, args.line1 - 1, args.line2, false)
  local changed = false
  for index, line in ipairs(lines) do
    local marker, state, rest = line:match("^(%s*[-+*]%s+%[)(.)%](.*)$")
    if not marker then
      marker, state, rest = line:match("^(%s*%d+[.)]%s+%[)(.)%](.*)$")
    end
    if not marker then
      marker, state, rest = line:match("^([ \t]+%d[%d.]*%.%d+%.?%s+%[)(.)%](.*)$")
    end
    if marker and next_state[state] and (rest == "" or rest:match("^%s")) then
      local row = args.line1 + index - 2
      if changed then
        vim.cmd.undojoin()
      end
      vim.api.nvim_buf_set_text(buf, row, #marker, row, #marker + 1, { next_state[state] })
      changed = true
    end
  end
end, { range = true, desc = "Cycle Markdown task states" })

map("n", "<C-Space>", "<cmd>MarkdownToggleTask<CR>", "Cycle Markdown task state")
map("x", "<C-Space>", ":MarkdownToggleTask<CR>gv", "Cycle selected Markdown task states")
