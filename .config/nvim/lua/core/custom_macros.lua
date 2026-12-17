vim.keymap.set('x', '@e', function()
    local a, b = vim.fn.line('v'), vim.fn.line('.')
    local s, e = math.min(a, b) - 1, math.max(a, b)

    local p = vim.bo.commentstring:match('^(.-)%s*%%s')
    p = ((p and p ~= '') and p or '#') .. ' '

    local original = vim.api.nvim_buf_get_lines(0, s, e, false)
    local result = { p .. 'EXPERIMENTAL' }

    vim.list_extend(result, original)
    vim.list_extend(result, { '', p .. p .. 'ORIGINAL' })
    vim.list_extend(result, vim.tbl_map(function(l) return p .. l end, original))

    vim.cmd('normal! \27')
    vim.api.nvim_buf_set_lines(0, s, e, false, result)
end, { desc = 'Create experimental code block' })
