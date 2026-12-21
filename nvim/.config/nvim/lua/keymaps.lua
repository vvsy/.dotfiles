-- spacebar as leader key
vim.g.mapleader = " "

-- search what I select in V
vim.keymap.set("v", "//", [[y/\V<C-R>=escape(@", '/\')<CR><CR>]])

-- buffers
vim.keymap.set("n", "<leader>n", ":bn<cr>")
vim.keymap.set("n", "<leader>p", ":bp<cr>")
vim.keymap.set("n", "<leader>x", ":bd<cr>")

-- go-to def
vim.keymap.set("n", '<leader>q', ':lua vim.lsp.buf.definition()<CR>')
vim.keymap.set('n', '<leader>q|', ':vsplit | lua vim.lsp.buf.definition()<CR>')
vim.keymap.set('n', '<leader>q-', ':belowright split | lua vim.lsp.buf.definition()<CR>')

-- outline: every class / def as Class.method, in file order (location list)
local function outline()
    local params = { textDocument = vim.lsp.util.make_text_document_params() }
    local responses = vim.lsp.buf_request_sync(
        0, "textDocument/documentSymbol", params, 2000) or {}
    local kinds = { Class = true, Method = true, Function = true }
    local items, buf = {}, vim.api.nvim_get_current_buf()
    local function walk(symbols, prefix)
        for _, s in ipairs(symbols) do
            local name = prefix .. s.name
            if kinds[vim.lsp.protocol.SymbolKind[s.kind]] then
                local pos = s.selectionRange.start
                table.insert(items, { bufnr = buf, lnum = pos.line + 1,
                                      col = pos.character + 1, text = name })
            end
            walk(s.children or {}, name .. ".")
        end
    end
    for _, response in pairs(responses) do
        walk(response.result or {}, "")
    end
    vim.fn.setloclist(0, {}, " ", { title = "Outline", items = items })
end
vim.keymap.set('n', '<leader>o', function() outline(); vim.cmd("lopen") end)
vim.keymap.set('n', '<leader>fs', function()
    outline(); require("telescope.builtin").loclist()
end)

-- Expand pane horizontally
vim.keymap.set('n', '<leader><leader>', ':vertical resize +4<CR>', { noremap = true, silent = true })

-- remove all trailing whitespace
vim.keymap.set('n', '<leader>tW', ':%s/\\s\\+$//e<CR>', { silent = true })

-- gitsigns
vim.keymap.set('n', ']c', ':Gitsigns next_hunk<CR>', { silent = true })
vim.keymap.set('n', '[c', ':Gitsigns prev_hunk<CR>', { silent = true })
vim.keymap.set('n', '<leader>gh', ':Gitsigns preview_hunk<CR>', { silent = true })
vim.keymap.set('n', '<leader>gr', ':Gitsigns reset_hunk<CR>', { silent = true })

-- Rotate pane
vim.keymap.set('n', '<leader>wr', '<C-w>r', { desc = 'Rotate panels right' })
vim.keymap.set('n', '<leader>wR', '<C-w>R', { desc = 'Rotate panels left' })
vim.keymap.set('n', '<leader>wx', '<C-w>x', { desc = 'Exchange panels' })

