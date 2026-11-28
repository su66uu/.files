return {
  {
    'TabbyML/vim-tabby',
    lazy = false,
    dependencies = {
      'neovim/nvim-lspconfig',
    },
    init = function()
      vim.g.tabby_agent_start_command = {
        '/Users/venkat.myla/.local/share/mise/installs/node/22.19.0/bin/node',
        '/opt/homebrew/lib/node_modules/tabby-agent/dist/node/index.js',
        '--stdio',
      }
      vim.g.tabby_inline_completion_trigger = 'manual'
      vim.g.tabby_inline_completion_keybinding_accept = '<C-l>'
      vim.g.tabby_inline_completion_keybinding_trigger_or_dismiss = '<C-\\>'
    end,
    config = function()
      -- shortcut: vim-tabby uses legacy LSP calls, remove when upstream updates its adapter.
      local adapter = require('tabby').lsp.nvim_lsp

      function adapter.request_inline_completion(params)
        local bufnr = vim.api.nvim_get_current_buf()
        local client = vim.lsp.get_clients { name = 'tabby', bufnr = bufnr }[1]
        if not client then
          return 0
        end

        local position = vim.lsp.util.make_position_params(0, client.offset_encoding)
        position.context = { triggerKind = params.trigger_kind }

        local request_id
        local function on_response(_, result)
          vim.fn['tabby#lsp#nvim_lsp#CallInlineCompletionCallback'](request_id, result)
        end
        local sent
        sent, request_id = client:request('textDocument/inlineCompletion', position, on_response, bufnr)
        return sent and request_id or 0
      end

      function adapter.cancel_request(id)
        local client = vim.lsp.get_clients { name = 'tabby' }[1]
        if id > 0 and client then
          client:cancel_request(id)
        end
      end

      function adapter.notify_event(params)
        local client = vim.lsp.get_clients { name = 'tabby' }[1]
        if client then
          client:notify('tabby/telemetry/event', params)
        end
      end
    end,
  },
}
