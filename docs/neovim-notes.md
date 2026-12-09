# Neovim notes cheatsheet

## Enable the wiki

In your Home Manager user configuration:

```nix
myHomeModules.tuiPrograms.nixvim = {
  enable = true;
  notes = {
    root = "~/Notes";
    # markdownLinkStyle = "file-relative"; # Default; also accepts "root-relative".
    # indexName = "current"; # Use current.md instead of index.md.
    # journalDirectory = "Meta/Journal";
    # reviewDirectory = "Meta/Reviews";
    # planDirectory = "Meta/Plans";
    # templates = [
    #   { pattern = "^projects/.*[.]md$"; file = "templates/project.md"; }
    # ];
  };
};
```

Set `root` to an existing directory. The index is optional; `:WikiIndex`
opens or creates it. Note templates apply only under `notes.root`.
Start `nvim` without a filename for recent files, projects, and shortcuts:
`w` finds a note, `s` searches note contents, and `d` opens today's journal.
Reopen the start screen with `:Dashboard`.

## Navigate any Markdown file

With `notes.root` set, these normal-mode shortcuts work in `.md`, `.markdown`,
and `.wiki` files, including project READMEs outside your wiki. Relative
Markdown links resolve from the current file; no project index is required.

By default, both `Space wa` and Marksman completion insert paths relative to
the file you're editing. For example, from `docs/setup.md` a link to a sibling
is `[Usage](usage.md)`, and a link one directory up is `[Home](../README.md)`.
`Enter` and `Space fp` use those same paths even outside the wiki.
Set `notes.markdownLinkStyle = "root-relative"` to generate links with a
leading `/` instead. The picker uses the wiki root; Marksman uses its project
root, which can differ outside the wiki. This setting affects new inline
Markdown links, not existing links or `[[wikilinks]]`.

| I want to… | Key or command |
| --- | --- |
| Move to the next / previous link | `Tab` / `Shift-Tab` |
| Follow the link under the cursor or open a missing note | `Enter` |
| Return to where I followed the link | `Backspace` |
| Preview a linked text file | `Space fp`; scroll with `j` / `k`, close with `q` or `Esc` |
| Jump to a heading in the current file | `Space wh` or `:WikiToc` |

## Move long URLs out of the paragraph

Put the cursor on `[manual](https://example.org/docs/manual)` and press
**`Space lc`** in normal mode. [link.vim](https://github.com/qadzek/link.vim)
changes it to `[manual][0]` and adds `[0]: https://example.org/docs/manual`
under `## Links` at the bottom of the file. A bare URL becomes `[0]` instead.
Conversion is on demand and works in Markdown without a wiki root.

| I want to… | Key or command |
| --- | --- |
| Convert one URL on the current line | `Space lc` or `:LinkConvertSingle` |
| Convert URLs on selected lines | Select lines with `V`, then `Space lc` (or `:'<,'>LinkConvertRange`) |
| Convert URLs throughout the document | `:LinkConvertAll` |
| See the URL behind a numbered reference | `:LinkPeek` |
| Jump between a reference and its definition | `:LinkJump` |
| Renumber references, merge duplicates, and remove unused definitions | `:LinkReformat` |

link.vim manages **numeric** labels. `:LinkReformat` rebuilds the reference
section; keep prose and named definitions outside that block. Conversion skips
internal links so file-relative Markdown links and `[[wikilinks]]` stay inline.

For navigation, wiki.vim's `Tab` / `Shift-Tab` and `Enter` overlap with
`:LinkNext` / `:LinkPrev` and `:LinkOpen`. `:LinkPeek` shows the reference
definition; `Space fp` shows the contents of a local file. Marksman still
supplies link completions. See `:help link-usage` for the full command list.

## Find, link, and maintain notes

`Space` is the leader key. The search, index, journal, review, and plan
shortcuts work from outside the wiki too.

| I want to… | Key or command |
| --- | --- |
| Open the configured notes index | `Space ww` or `:WikiIndex` |
| Find a note by path | `Space wz` or `:NotesFind` |
| Search note text under `notes.root` | `Space W`, `Space w/`, or `:NotesGrep` |
| Find tagged notes | `Space wo` or `:WikiTags` |
| Insert a link to an existing note | `Space wa` (normal/visual) or `Ctrl-Q` (insert) |
| Make a link from the word under the cursor | `Enter` in normal mode |
| Make a link from a phrase | Select the text and press `Enter`, or use `gl` with a motion (e.g. `gliw`) |
| Open or create a note by name | `Space wn` or `:WikiOpen projects/my-note` |
| Find backlinks to this note | `Space wgb` or `:WikiGraphFindBacklinks` |
| Rename a note and update its backlinks | `Space wr` or `:WikiPageRename` |
| Rename a heading and update its backlinks | `F2` or `:WikiPageRenameSection` |

New links use the Markdown form `[label](path.md)`. `[[note]]` and `[[note|label]]`
also work; include the directory in the target when linking across folders.
For headings use `[label](note.md#heading-slug)` or `[[note#Heading]]`.
For an existing local resource such as a PDF, use its relative path in a
Markdown link, e.g. `[manual](../resources/manual.pdf)`. Web links and
local resources open through the system's default application.
`Space fp` shows the saved file in a read-only floating window with Telescope's
preview colors and syntax highlighting. It also works on local filenames outside the wiki.
Add `:topic:` to a note to make it discoverable via the tag picker.

Existing notes are saved when following wiki links. Write new notes with
`:w` to keep them.

`:WikiExport` passes the whole buffer (or the selected line range) to Pandoc.
It defaults to a PDF in Neovim's temporary directory and doesn't open it.
Use `:WikiExport note.html` to write HTML, or `:WikiExport -view note.pdf`
to open the PDF after exporting. Pandoc must be available to Neovim; PDF
also requires a PDF engine, such as LaTeX. If conversion fails, wiki.vim
can still print an export path and leave a `note.md.tmp` next to the note.

If normal-mode `Enter` doesn't create or follow a link, run
`:verbose nmap <CR>` inside a Markdown file. It
should show `<Plug>(wiki-link-follow)`. A build without `notes.root` set
doesn't load wiki.vim.

## Edit inside delimiters

| Target | Select | Change |
| --- | --- | --- |
| Inside `(...)` | `vi(` | `ci(` |
| Inside `[...]` | `vi[` | `ci[` |
| Inside `{...}` | `vi{` | `ci{` |
| Link label in `[label](target)` | `vit` | `cit` |
| Link target in `[label](target)` | `viu` | `ciu` |

The bracket-specific commands are built into Neovim. The link text objects
come from wiki.vim and also work in Markdown files outside the wiki. In LaTeX
buffers, VimTeX's `vid` and `cid` work inside the surrounding delimiters without specifying
the bracket type; `vad` includes the delimiters.

## Journal, reviews, and plans

| I want to… | Key or command |
| --- | --- |
| Open today's journal entry | `Space wjd` or `:WikiJournal` |
| Move to the previous or next existing entry | `Space wjp` / `Space wjn` from a journal entry |
| Draft a summary from journal entries | `Space wu` / `Space wm` for the week/month, from the journal |
| Open this week's review | `Space wjw` or `:WikiReview` |
| Open next week's plan | `Space wpw`, `Space wjP`, or `:WikiPlan` |

New daily notes, reviews, and plans start with simple templates. Reviews
and plans use `YYYY-Www.md`, with the ISO week-year. They are separate from
the summaries generated from journal entries. Existing files are opened
as-is. To use your own template, point `notes.templates` at it; the first
matching readable template wins. Patterns use Vim regex against paths
relative to the wiki root, including `.md`. Template files can use
wiki.vim's `{name}` and `{date}` placeholders (`:help wiki-templates-format`).

## Completion and snippets

Marksman supplies Markdown link and heading suggestions to Blink. For
cross-file suggestions, the notes tree needs a `.git` or `.marksman.toml`
at its root. Wiki-wide `Space wa` insertion also works without Marksman.

If you also want Marksman to complete `[[wikilinks]]`, set it to suggest
file paths so wiki.vim can follow the same targets. Add this to the wiki's
`.marksman.toml`:

```toml
[completion]
wiki.style = "file-path-stem"
```

Wikilinks resolve relative to the current note first, then against the
wiki root if the relative file doesn't exist.

- `Tab` / `Shift-Tab` cycle through suggestions and put the selected text
  into the buffer. You can keep typing without pressing `Enter`.
  `Enter` or `Ctrl-Y` explicitly accepts the selected item; `Ctrl-E` closes
  the menu. `Ctrl-Space` or `Ctrl-J` opens it or toggles documentation.
- The menu shows up to 12 items, including buffer words, link targets, paths,
  and snippets.
- Type `mdlink`, `mdtask`, `mdfence`, or `mdtable`, then select the snippet
  and press `Enter` to expand it. `Tab` / `Shift-Tab` (or `Ctrl-L` / `Ctrl-H`)
  jump between its placeholders.

## Tables and tasks

| I want to… | Key or command |
| --- | --- |
| Enable or disable table editing in this buffer | `Space tm` or `:TableModeToggle` |
| Create a table | With table mode on, type `\| Name \| Value \|`, then `\|\|` on the next line, then a data row |
| Convert delimited lines to table rows | Select lines and use `Space tt` or `:'<,'>Tableize` |
| Move one cell left / right / up / down | `[\|` / `]\|` / `{\|` / `}\|` in normal mode |
| Add a row | Open a line with `o` / `O` and type a pipe row |
| Add a column after or before | `Space tic` / `Space tiC` |
| Delete a row or column | `Space tdd` / `Space tdc` |
| Realign the table under the cursor | `Space tr` in table mode, or `:TableModeRealign` anytime |
| Continue a list | `Enter` in insert mode or `o` / `O` in normal mode |
| Indent or unindent a list item | `>>` / `<<` in normal mode, `Ctrl-T` / `Ctrl-D` in insert mode |
| Toggle a bullet or checklist marker on a line or selection | `Space ll` / `Space lt` |
| Change a task's state | `Ctrl-Space` in normal or visual mode, or `:MarkdownToggleTask` |
| Wrap a word or selection in italic, strikethrough, or bold | `Space i`, `Space s`, or `Space b` |
| Insert today's date in front of the cursor | `Space d` in normal mode |

Markdown uses two spaces per indentation step. In a consecutive numbered
list, `>>` or `Ctrl-T` nests an item under its previous sibling, and `<<`
or `Ctrl-D` brings it back out. For example, press `Enter` after `2. That`,
then `Ctrl-T` to start `2.1`; `Enter` continues with `2.2`. The dotted
labels are a plain-text outline. For a list that also renders as nested
Markdown, use single-number markers (`1.`, `2.`) and indent the child list
to the start of the parent item's text.

Cell motions and column editing require table mode. `:Tableize` converts
rows; add the Markdown header separator yourself if you didn't include one.

Checkboxes cycle `[ ]` → `[/]` → `[x]` → `[-]` → `[ ]`. Legacy `[X]` and
`[w]` are recognized as complete and won't-do. `Ctrl-Space` adds an unchecked
task marker to plain text or a regular list item. Cycling a parent applies
its new state to its descendants; cycling a child updates its ancestors.
A parent with mixed child states becomes `[/]`; if the children all have
the same state, the parent reflects that state.
