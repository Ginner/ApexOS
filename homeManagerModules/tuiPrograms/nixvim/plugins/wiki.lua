local M = {}

local function notes_root()
  local root = vim.uv.fs_realpath(vim.g.wiki_root)
  if root and vim.fn.isdirectory(root) == 1 then
    return root
  end
end

local function relative_path(directory, path)
  local prefix = ""
  while true do
    local relative = vim.fs.relpath(directory, path)
    if relative then
      return prefix .. relative
    end
    directory = vim.fs.dirname(directory)
    prefix = "../" .. prefix
  end
end

local function encode_path(path)
  return vim.fn["wiki#url#utils#url_encode_specific"](path, "% +()#?<>:")
end

function M.relative_completions(ctx, items)
  local client = vim.lsp.get_clients({ bufnr = ctx.bufnr, name = "marksman" })[1]
  if not client or not client.root_dir then
    return items
  end
  local directory = vim.fs.dirname(vim.api.nvim_buf_get_name(ctx.bufnr))
  for _, item in ipairs(items) do
    local edit = item.textEdit
    if item.client_id == client.id and edit then
      -- Marksman can replace just the destination, or an entire unfinished [label]( link.
      local label, url = edit.newText:match("^(%[.*%]%()(/.+)%)$")
      url = url or edit.newText
      local path, anchor = url:match("^/([^/#][^#]*)(.*)$")
      if path then
        path = vim.uri_decode(path)
        -- Only inline file/heading candidates use the workspace path as their label.
        if item.label == path or vim.startswith(item.label, path .. " / ") then
          local target = vim.fs.joinpath(client.root_dir, path)
          local relative = encode_path(relative_path(directory, target)) .. anchor
          edit.newText = label and (label .. relative .. ")") or relative
        end
      end
    end
  end
  return items
end

local function with_root(action)
  local root = notes_root()
  if root then
    action(root)
  else
    vim.notify("Wiki directory does not exist: " .. vim.g.wiki_root, vim.log.levels.WARN)
  end
end

local function week_file(root, directory, next_week)
  local date = os.date("*t")
  date.hour, date.min, date.sec = 12, 0, 0
  date.day = date.day + (next_week and 7 or 0)
  local week = os.date("%G-W%V", os.time(date))
  local folder = vim.fs.joinpath(root, directory)
  vim.fn.mkdir(folder, "p")
  vim.cmd.edit({ args = { vim.fs.joinpath(folder, week .. ".md") }, magic = { file = false } })
end

function M.setup(opts)
  vim.filetype.add({ extension = { wiki = "markdown" } })
  vim.g.wiki_root = vim.fn.fnamemodify(vim.fs.normalize(opts.root), ":p")
  vim.g.wiki_index_name = opts.indexName
  vim.g.wiki_filetypes = { "md", "markdown", "wiki" }
  vim.g.wiki_global_load = 1
  vim.g.wiki_completion_enabled = 0
  vim.g.wiki_tag_scan_num_lines = "all"
  vim.g.wiki_write_on_nav = 1
  vim.g.wiki_journal = { name = opts.journalDirectory }
  vim.g.wiki_template_title_week = "# %(year) week %(week) - Review"
  vim.g.wiki_template_title_month = "# %(year).%(month) - Review"

  local function markdown_link()
    return {
      link_type = "md",
      url_extension = ".md",
      url_transform = function(text)
        local directory, title = text:match("^(.*[/])([^/]*)$")
        local slug = vim.fn.tolower(vim.trim(title or text)):gsub("%s+", "-"):gsub("[%*#]", "")
        return (directory or "") .. slug
      end,
      path_transform = function(path)
        if opts.markdownLinkStyle == "root-relative" then
          local from_root = vim.fs.relpath(vim.fn["wiki#get_root"](), path)
          if from_root then
            return "/" .. encode_path(from_root)
          end
        end
        return encode_path(relative_path(vim.fn.expand("%:p:h"), path))
      end,
      link_text = function(path)
        return vim.fn["wiki#toc#get_page_title"](path)
      end,
    }
  end

  vim.g.wiki_link_creation = {
    md = markdown_link(),
    markdown = markdown_link(),
  }
  vim.g.wiki_link_schemes = {
    wiki = {
      resolver = function(url)
        local resolve = vim.fn["wiki#url#resolvers#wiki"]
        local resolved = resolve(url)
        if not url.stripped:match("^[/#]") and vim.fn.filereadable(resolved.path) == 0 then
          local from_root = resolve(vim.tbl_extend("force", url, { stripped = "/" .. url.stripped }))
          if vim.fn.filereadable(from_root.path) == 1 then
            return from_root
          end
        end
        return resolved
      end,
    },
    md = {
      resolver = function(url)
        local target = vim.fn["wiki#url#utils#url_decode"](vim.split(url.stripped, "#", { plain = true })[1])
        local extension = vim.fn.fnamemodify(target, ":e")
        if target ~= "" and not vim.tbl_contains(vim.g.wiki_filetypes, extension) then
          local file = vim.fn["wiki#url#resolvers#file"](vim.tbl_extend("force", url, {
            scheme = "file",
            stripped = target,
          }))
          if vim.fn.filereadable(file.path) == 1 then
            return file
          end
        end
        return vim.fn["wiki#url#resolvers#md"](url)
      end,
    },
  }
  vim.g.wiki_select_method = {
    pages = function()
      require("wiki.telescope").pages({
        find_command = { "rg", "--files", "-g", "*.md", "-g", "*.markdown", "-g", "*.wiki" },
      })
    end,
    tags = function()
      require("wiki.telescope").tags()
    end,
    toc = function()
      require("wiki.telescope").toc()
    end,
    -- This picker only replaces visual text after an item has been selected.
    links = function(mode)
      require("wiki.ui_select").links(mode)
    end,
  }
  vim.g.wiki_mappings_global = {
    ["<plug>(wiki-tags)"] = "<leader>wo",
    ["<plug>(wiki-journal)"] = "<leader>wjd",
  }
  vim.g.wiki_mappings_local = {
    ["<plug>(wiki-toc)"] = "<leader>wh",
    ["<plug>(wiki-export)"] = "<leader>wE",
    ["x_<plug>(wiki-export)"] = "<leader>wE",
  }
  vim.g.wiki_mappings_local_journal = {
    ["<plug>(wiki-journal-next)"] = "<leader>wjn",
    ["<plug>(wiki-journal-prev)"] = "<leader>wjp",
  }

  local function note_path(ctx)
    local root = notes_root()
    return root and vim.fs.relpath(root, vim.fn.resolve(ctx.path))
  end

  local templates = {}
  for _, rule in ipairs(opts.templates or {}) do
    local pattern = vim.regex(rule.pattern)
    local file = vim.fs.normalize(rule.file)
    table.insert(templates, {
      match_func = function(ctx)
        local path = note_path(ctx)
        return path ~= nil and pattern:match_str(path) ~= nil
      end,
      source_filename = vim.startswith(file, "/") and file or vim.fs.joinpath(vim.g.wiki_root, file),
    })
  end

  local function template(directory, filename_pattern, title, sections)
    table.insert(templates, {
      match_func = function(ctx)
        local path = note_path(ctx)
        return path ~= nil and vim.fs.dirname(path) == directory and ctx.name:match(filename_pattern) ~= nil
      end,
      source_func = function(ctx)
        vim.api.nvim_buf_set_lines(0, 0, -1, false, { "# " .. ctx.name .. title, "", unpack(sections) })
      end,
    })
  end
  template(opts.journalDirectory, "^%d%d%d%d%-%d%d%-%d%d$", "", { "## Notes", "", "## Tasks", "", "- [ ] " })
  template(opts.reviewDirectory, "^%d%d%d%d%-W%d%d$", " - Review", { "## What went well", "", "## What to change", "" })
  template(opts.planDirectory, "^%d%d%d%d%-W%d%d$", " - Plan", { "## Priorities", "", "- [ ] " })
  vim.g.wiki_templates = templates

  vim.api.nvim_create_user_command("NotesFind", function()
    with_root(function()
      vim.cmd.WikiPages()
    end)
  end, { desc = "Find a wiki page" })
  vim.api.nvim_create_user_command("NotesGrep", function()
    with_root(function(root)
      require("telescope.builtin").live_grep({
        cwd = root,
        prompt_title = "Search notes",
        glob_pattern = { "*.md", "*.markdown", "*.wiki" },
      })
    end)
  end, { desc = "Search text across wiki pages" })
  vim.api.nvim_create_user_command("WikiReview", function()
    with_root(function(root)
      week_file(root, opts.reviewDirectory, false)
    end)
  end, { desc = "Open this week's review" })
  vim.api.nvim_create_user_command("WikiPlan", function()
    with_root(function(root)
      week_file(root, opts.planDirectory, true)
    end)
  end, { desc = "Open next week's plan" })

  vim.keymap.set("n", "<leader>wz", "<cmd>NotesFind<CR>", { desc = "Find a wiki page" })
  vim.keymap.set("n", "<leader>W", "<cmd>NotesGrep<CR>", { desc = "Search notes" })
  vim.keymap.set("n", "<leader>w/", "<cmd>NotesGrep<CR>", { desc = "Search notes" })
  vim.keymap.set("n", "<leader>wjw", "<cmd>WikiReview<CR>", { desc = "Open this week's review" })
  vim.keymap.set("n", "<leader>wpw", "<cmd>WikiPlan<CR>", { desc = "Open next week's plan" })
  vim.keymap.set("n", "<leader>wjP", "<cmd>WikiPlan<CR>", { desc = "Open next week's plan" })
end

return M
