# Neovim notes cheatsheet

## Enable the wiki

In your Home Manager user configuration:

```nix
myHomeModules.tuiPrograms.nixvim = {
  enable = true;
  notes = {
    root = "~/Notes";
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
opens or creates it. Wiki actions are scoped to this directory; regular
Markdown files still get Treesitter, completion, tables, lists, and tasks.
Start `nvim` without a filename for recent files, projects, and shortcuts:
`w` finds a note, `s` searches note contents, and `d` opens today's journal.
Reopen the start screen with `:Dashboard`.

## Find, link, and maintain notes

`Space` is the leader key. The search, index, journal, review, and plan
shortcuts work from outside the wiki too.

| I want to… | Key or command |
| --- | --- |
| Open the wiki index | `Space ww` or `:WikiIndex` |
| Find a note by path | `Space wz` or `:NotesFind` |
| Search the text of all notes | `Space w/` or `:NotesGrep` |
| Find tagged notes | `Space wo` or `:WikiTags` |
| Jump to a heading in this note | `Space wh` or `:WikiToc` |
| Insert a link to an existing note | `Space wa` (normal/visual) or `Ctrl-Q` (insert) |
| Make a link from some text | Select the text and press `Enter`, or use `gl` with a motion (e.g. `gliw`) |
| Follow a link or open a missing note | `Enter` in normal mode |
| Return from a link | `Backspace` in normal mode |
| Jump to the next or previous link | `Tab` / `Shift-Tab` in normal mode |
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
Add `:topic:` to a note to make it discoverable via the tag picker.

Existing notes are saved when following wiki links. Write new notes with
`:w` to keep them.

## Journal, reviews, and plans

| I want to… | Key or command |
| --- | --- |
| Open today's journal entry | `Space wjd` or `:WikiJournal` |
| Move to the previous or next existing entry | `Space wjp` / `Space wjn` from a journal entry |
| Draft a summary from journal entries | `Space wu` / `Space wm` for the week/month, from the journal |
| Open this week's review | `Space wjw` or `:WikiReview` |
| Open next week's plan | `Space wjP` or `:WikiPlan` |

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

- In insert mode, `Ctrl-Space` or `Ctrl-J` opens completion or toggles its documentation.
  `Ctrl-N` / `Ctrl-P` select, `Ctrl-Y` accepts, and `Ctrl-E` dismisses it.
- Markdown completion is capped at six items. It offers link targets, paths,
  and snippets, with no buffer-word suggestions. `Enter` remains an editing
  key in Markdown: newline, continue a list, or move to the next table row.
- Type `mdlink`, `mdtask`, `mdfence`, or `mdtable`, then select and accept
  the snippet. Use `Ctrl-L` / `Ctrl-H` to jump between its placeholders.

## Tables and tasks

| I want to… | Key or command |
| --- | --- |
| Create a table with three columns and two body rows | `:MkdnTable 3 2` |
| Move between cells | `Tab` / `Shift-Tab` in insert mode |
| Add a row below or above | `Space ir` / `Space iR` |
| Add a column after or before | `Space ic` / `Space iC` |
| Delete a row or column | `Space dr` / `Space dc` |
| Realign the table under the cursor | `Space tf` or `:MkdnTableFormat` |
| Change a task's state | `Ctrl-Space` in normal or visual mode, or `:MkdnToggleToDo` |

Checkboxes cycle `[ ]` → `[/]` → `[x]` → `[-]` → `[ ]`. Legacy `[X]` and
`[w]` are recognized as complete and won't-do. The toggle affects the
selected task lines without changing their parents or children. Use the
`mdtask` snippet to start a new task.
