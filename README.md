# toc.nvim

A Table of Contents browser for LaTeX documents in Neovim.

`toc.nvim` parses the sectioning commands in the current buffer and presents
them in a navigable, collapsible tree inside a floating window. Pick an entry
and the cursor jumps straight to it.

Recognised sectioning commands:

| LaTeX command       | Level |
|---------------------|-------|
| `\part{...}`        | 1     |
| `\chapter{...}`     | 2     |
| `\section{...}`     | 3     |
| `\subsection{...}`  | 4     |
| `\subsubsection{...}` | 5   |

Each entry is automatically numbered (e.g. `1`, `1.1`, `1.1.2`), and content
after a `%` comment is ignored when scanning.

## Requirements

- Neovim 0.8+
- [nui.nvim](https://github.com/MunifTanjim/nui.nvim)

## Installation

### lazy.nvim

```lua
{
  "mattgh2/toc.nvim",
  dependencies = { "MunifTanjim/nui.nvim" },
  config = function()
    require("toc").setup()
  end,
}
```

### packer.nvim

```lua
use({
  "mattgh2/toc.nvim",
  requires = { "MunifTanjim/nui.nvim" },
  config = function()
    require("toc").setup()
  end,
})
```

`setup()` registers the `:TOC` command and the highlight groups, so it must be
called once for the plugin to work.

## Usage

Open a LaTeX file and run:

```
:TOC
```

A floating window opens with the document outline. Inside it:

| Key    | Action                          |
|--------|---------------------------------|
| `<CR>` | Jump to the section under the cursor and close |
| `l`    | Expand the node under the cursor |
| `h`    | Collapse the node under the cursor |
| `q`    | Close the window                |

## Creating a mapping

Bind `:TOC` to a key in your config:

```lua
vim.keymap.set("n", "<leader>t", "<cmd>TOC<cr>", { desc = "Table of Contents" })
```

To scope the mapping to LaTeX buffers only:

```lua
vim.api.nvim_create_autocmd("FileType", {
  pattern = "tex",
  callback = function(args)
    vim.keymap.set("n", "<leader>t", "<cmd>TOC<cr>", {
      buffer = args.buf,
      desc = "Table of Contents",
    })
  end,
})
```

## which-key integration

If you use [which-key.nvim](https://github.com/folke/which-key.nvim), register
the mapping so it shows up in the popup.

With the current (spec) API:

```lua
require("which-key").add({
  { "<leader>t", "<cmd>TOC<cr>", desc = "Table of Contents" },
})
```

With the older `register` API:

```lua
require("which-key").register({
  ["<leader>t"] = { "<cmd>TOC<cr>", "Table of Contents" },
})
```

In lazy.nvim you can also attach the mapping directly to the plugin spec so
which-key picks up the description automatically:

```lua
{
  "mattgh2/toc.nvim",
  dependencies = { "MunifTanjim/nui.nvim" },
  keys = {
    { "<leader>t", "<cmd>TOC<cr>", desc = "Table of Contents" },
  },
  config = function()
    require("toc").setup()
  end,
}
```

## Highlighting

The tree uses one highlight group per level, linked to common groups by
default. Override them after your colorscheme loads to customise:

| Group    | Default link | Used for         |
|----------|--------------|------------------|
| `TocH1`  | `Title`      | `\part`          |
| `TocH2`  | `Function`   | `\chapter`       |
| `TocH3`  | `String`     | `\section`       |
| `TocH4`  | `Identifier` | `\subsection`    |
| `TocH5`  | `Comment`    | `\subsubsection` |

```lua
vim.api.nvim_set_hl(0, "TocH1", { fg = "#e0af68", bold = true })
```
