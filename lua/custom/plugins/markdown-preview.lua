vim.pack.add { 'https://github.com/MeanderingProgrammer/render-markdown.nvim' }

require('render-markdown').setup {
  completions = { blink = { enabled = true } },
}

vim.keymap.set('n', '<leader>mp', '<cmd>RenderMarkdown toggle<cr>', { desc = 'Toggle [M]arkdown [P]review' })
