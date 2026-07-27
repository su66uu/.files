return {
  {
    'TabbyML/vim-tabby',
    lazy = false,
    dependencies = {
      'neovim/nvim-lspconfig',
    },
    init = function()
      vim.g.tabby_agent_start_command = {
        '/opt/homebrew/opt/node@22/bin/node',
        '/opt/homebrew/lib/node_modules/tabby-agent/dist/node/index.js',
        '--stdio',
      }
      vim.g.tabby_inline_completion_trigger = 'auto'
      vim.g.tabby_inline_completion_keybinding_accept = '<C-l>'
      vim.g.tabby_inline_completion_keybinding_trigger_or_dismiss = '<C-\\>'
    end,
  },
}
