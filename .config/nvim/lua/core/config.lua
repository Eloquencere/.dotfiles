vim.g.loaded_matchparen = 1  -- disable built-in matchparen; vim-matchup handles it

-- Don't let ~/.local/state/nvim/lsp.log balloon to megabytes: nvim writes every LSP server's
-- then logs verbatim. Re-enable with `:lua vim.lsp.log.set_level("warn")` to debug an LSP.
vim.lsp.log.set_level("off")

-- Appearance
vim.opt.number         = true
vim.opt.relativenumber = true
vim.opt.cursorline     = true
vim.opt.termguicolors  = true
vim.opt.signcolumn     = "yes"
vim.opt.wrap           = false
-- vim.opt.scrolloff      = 10    -- Keep 10 lines above/below cursor
-- vim.opt.sidescrolloff  = 8     -- Keep 8 columns left/right cursor

-- Intricate settings
vim.opt.clipboard:append("unnamedplus")
-- TEMPORARY WORKAROUND: wl-clipboard's focus-stealing helper window makes GNOME
-- dash-to-dock/ubuntu-dock flash on every copy/paste (especially Neovim yanks).
-- Use xclip instead; remove this block if Mutter/dash-to-dock handles wl-clipboard
-- helper windows properly or clipboard provider changes.
vim.g.clipboard = {
  name = "xclip",
  copy = {
    ["+"] = { "xclip", "-selection", "clipboard" },
    ["*"] = { "xclip", "-selection", "primary" },
  },
  paste = {
    ["+"] = { "xclip", "-selection", "clipboard", "-o" },
    ["*"] = { "xclip", "-selection", "primary", "-o" },
  },
  cache_enabled = 1,
}
vim.opt.modelines  = 0

-- Tabs and Indentation
vim.opt.tabstop       = 4    -- Number of spaces a tab character takes up
vim.opt.softtabstop   = 4
vim.opt.shiftwidth    = 4    -- Amount of spaces ">>" & "<<" take up
vim.opt.expandtab     = true
vim.opt.autoindent    = true
vim.opt.smartindent   = true
vim.opt.breakindent   = true
vim.opt.formatoptions = "jcroql"

-- Search
vim.opt.ignorecase = true
vim.opt.smartcase  = true

-- Split Windows
vim.opt.splitright = true
vim.opt.splitbelow = true

-- -- Enabling syntax highlighting for verilog files
-- vim.api.nvim_create_autocmd(
--     { "BufRead", "BufNewFile" }, 
--     {
--         pattern = { "*.v" },
--         callback = function()
--             vim.cmd("setfiletype verilog")
--         end,
--     }
-- )

-- Setting comment strings & disabling syntax highlighting
vim.api.nvim_create_autocmd(
    { "FileType" },
	{ 
	    pattern = { "fortran" },
	    callback = function()
            vim.opt_local.commentstring = "// %s"
            vim.cmd("syntax off")
	    end,
    }
)

-- -- Disabling the annoying snapping behaviour
-- vim.api.nvim_create_autocmd("FileType", {
--   pattern = { "systemverilog", "verilog" },
--   callback = function()
--     vim.bo.indentkeys = "!^F,o,O,0),0}"
--   end,
-- })

