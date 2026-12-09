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

map("n", "<leader>lc", "<Plug>(LinkVim-ConvertSingle)", "Convert URL to a reference link")
map("x", "<leader>lc", "<Plug>(LinkVim-ConvertRange)", "Convert URLs on selected lines to reference links")
map("n", "<leader>ll", "<Plug>(mkdx-toggle-list-n)", "Toggle Markdown list item")
map("x", "<leader>ll", "<Plug>(mkdx-toggle-list-v)", "Toggle Markdown list items")
map("n", "<leader>lt", "<Plug>(mkdx-toggle-checklist-n)", "Toggle Markdown checklist item")
map("x", "<leader>lt", "<Plug>(mkdx-toggle-checklist-v)", "Toggle Markdown checklist items")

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

vim.api.nvim_buf_create_user_command(buf, "MarkdownToggleTask", function(args)
  require("apex.markdown-tasks").toggle(buf, args.line1, args.line2)
end, { range = true, desc = "Cycle Markdown task states" })

map("n", "<C-Space>", "<cmd>MarkdownToggleTask<CR>", "Cycle Markdown task state")
map("x", "<C-Space>", ":MarkdownToggleTask<CR>gv", "Cycle selected Markdown task states")
