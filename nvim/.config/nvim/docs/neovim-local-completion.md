# Local AI code completion in Neovim

Research checked 28 November 2026. The local Tabby backend now serves Qwen2.5-Coder 1.5B Base. The plugin alternatives below are available if you want different editor controls.

**Start with Minuet + llama.cpp + Qwen2.5-Coder 1.5B Base.** Minuet gives you the most control over when and where suggestions appear, while its inline mode fits alongside your existing Blink completion menu. **Use llama.vim** if you'd rather use llama.cpp's native infill API with fewer editor-side settings to wire up. Both can run inference locally without a paid API. [Minuet configuration](https://github.com/milanglacier/minuet-ai.nvim#configuration) · [llama.vim setup](https://github.com/ggml-org/llama.vim#llamacpp-setup)

## Neovim plugins

| Plugin | Controls you gain | Backend and trade-offs |
| --- | --- | --- |
| **Minuet** | Manual or automatic ghost text, automatic trigger allowlist and ignore list by filetype, accept by word or line, debounce, throttle, prompt context length and prefix/suffix ratio. It also supports an optional Blink menu source and Neovim 0.12+ native inline completion. | Your existing llama.cpp works through `/v1/completions` with the documented Qwen FIM prompt template. Ollama is another option. Use one inline UI at a time. [Configuration and integrations](https://github.com/milanglacier/minuet-ai.nvim#configuration) · [Local model recipes](https://github.com/milanglacier/minuet-ai.nvim#llm-provider-examples) |
| **llama.vim** | Automatic or manual FIM, separate full/line/word acceptance mappings, prefix/suffix line limits, token and time budgets, optional extra-context ring buffer and performance display. | Direct llama.cpp `/infill` endpoint. The default `<Tab>` accept and `<C-l>` cycle keys are configurable. Start with the extra-context ring disabled (`ring_n_chunks = 0`) if you want to evaluate current-file suggestions alone. [Plugin setup](https://github.com/ggml-org/llama.vim#plugin-configuration) · [Full option reference](https://github.com/ggml-org/llama.vim/blob/master/doc/llama.txt) |
| **FIMLoom** | Focused ghost text, dedicated trigger/accept/dismiss mappings, automatic trigger switch, filetype allow/deny lists, separate prefix/suffix byte budgets, generation settings and request timeouts. | Early v0.1 plugin. Its llama.cpp adapter uses the native infill endpoint and its Ollama adapter requires a suffix-aware model template. Useful if you want configurable inline completion and optional server lifecycle control. [Configuration and backend setup](https://github.com/AnkurAlpha/fimloom.nvim#configuration) |

Tabby's Vim plugin exposes a small editor configuration surface. The Tabby agent has its own `~/.tabby-client/agent/config.toml` for settings such as completion count, and the server has separate model and completion settings. If your only issue is agent-side tuning, you can change that without switching plugins. The alternatives above use their documented inference endpoints directly, so the existing Tabby server's indexed repository context is a feature to account for if you rely on it. [Tabby Vim options](https://tabby.tabbyml.com/docs/extensions/installation/vim/) · [Agent settings](https://tabby.tabbyml.com/docs/extensions/configurations/) · [Server completion](https://tabby.tabbyml.com/docs/administration/code-completion/) · [Context providers](https://tabby.tabbyml.com/docs/administration/context/)

If you chiefly want to replace the Vim frontend while keeping your Tabby server, a candidate is `nvim-lspconfig`'s `tabby_ml` config with Neovim's built-in inline completion. The agent advertises standard inline completion and also exposes Tabby-specific methods for collecting extra context. Set the desired filetypes explicitly and verify the behavior you rely on before switching. [tabby_ml configuration](https://github.com/neovim/nvim-lspconfig/blob/master/lsp/tabby_ml.lua) · [Tabby Agent protocol](https://github.com/TabbyML/tabby/tree/main/clients/tabby-agent) · [Neovim inline completion](https://neovim.io/doc/user/lsp/#lsp-inline_completion)

## Models for this 16 GiB Apple Silicon Mac

Fill-in-the-middle (FIM) uses code on both sides of the cursor to predict the missing span. Use the **Base** variants of Qwen2.5-Coder for this setup. Your Mac has 16 GiB of shared memory, so the table gives a test order without assuming all 16 GiB is available to inference. [Qwen FIM evaluation and licenses](https://qwenlm.github.io/blog/qwen2.5-coder-family/) · [llama.cpp server context controls](https://github.com/ggml-org/llama.cpp/blob/master/tools/server/README.md)

| Model | When to try it |
| --- | --- |
| **Qwen2.5-Coder 1.5B Base** | First choice for interactive completion and Apache 2.0 terms. The installed llama.cpp build has a preset that selects a Q8_0 GGUF. [Qwen model card](https://huggingface.co/Qwen/Qwen2.5-Coder-1.5B) · [Preset source](https://github.com/ggml-org/llama.cpp/blob/952a47f/common/arg.cpp#L3258-L3287) |
| **Qwen2.5-Coder 7B Base** | Try if 1.5B routinely misses useful completions and you have room for a larger model. Keep the context modest and measure response time alongside your normal workload. Apache 2.0. The llama.cpp publisher provides a Q8_0 GGUF, and Ollama offers a smaller Q4_K_M tag. [Qwen model card](https://huggingface.co/Qwen/Qwen2.5-Coder-7B) · [llama.cpp GGUF](https://huggingface.co/ggml-org/Qwen2.5-Coder-7B-Q8_0-GGUF) · [Ollama Q4_K_M tag](https://ollama.com/library/qwen2.5-coder:7b-base-q4_K_M) |
| **Mellum 4B Base** | An Apache 2.0 model from JetBrains trained for code completion, worth comparing against Qwen. FIMLoom documents the official GGUF and the llama.cpp `--spm-infill` flag for its suffix-prefix-middle token order. [JetBrains model card](https://huggingface.co/JetBrains/Mellum-4b-base) · [FIMLoom Mellum recipe](https://github.com/AnkurAlpha/fimloom.nvim#llamacpp) |
| **Qwen2.5-Coder 3B Base** | An intermediate-sized evaluation option. The Qwen Research license limits its default grant to non-commercial research or evaluation and says commercial use requires requesting a license. [3B license](https://huggingface.co/Qwen/Qwen2.5-Coder-3B/blob/main/LICENSE) |

## Trial with your config

Your checkout uses Neovim 0.12.4 and already has Blink and `llama-server`. The Tabby spec currently uses manual mode and `<C-l>` to accept. Its trigger is `<C-\>`. Check whether that key is available in the session where you want to run the trial, especially if you use a separate terminal plugin remotely. Keep the AI accept key separate from Blink's menu keys. [Tabby spec](../lua/custom/plugins/tabby.lua) · [Blink setup](../init.lua#L702)

Start the installed server in a terminal. The preset uses port 8012, can download weights on first use, and the context flag below overrides its default. [Preset source](https://github.com/ggml-org/llama.cpp/blob/952a47f/common/arg.cpp#L3258-L3287) · [Server flags and health endpoint](https://github.com/ggml-org/llama.cpp/blob/master/tools/server/README.md)

```sh
llama-server --fim-qwen-1.5b-default --host 127.0.0.1 --ctx-size 4096
```

For Minuet, use its [llama.cpp Qwen recipe](https://github.com/milanglacier/minuet-ai.nvim#llamacpp-qwen-25-coder15b), set `end_point = 'http://127.0.0.1:8012/v1/completions'`, and start with these additional setup fields. The recipe supplies the model-specific FIM tokens. The upstream recipe starts at 512 characters. Increase it if the model regularly misses relevant context. [Minuet options](https://github.com/milanglacier/minuet-ai.nvim#configuration)

```lua
n_completions = 1,
context_window = 512,
virtualtext = {
  auto_trigger_ft = {},
  show_on_completion_menu = false,
  keymap = { next = '<M-]>', accept = '<C-l>', dismiss = '<M-e>' },
},
```

Use one AI completion plugin during the trial. After the server reports ready at `/health`, test a manual request inside an existing function with code below the cursor. If the suggestions and latency suit you, add the filetypes where you want automatic requests to `virtualtext.auto_trigger_ft`. If the terminal intercepts a Meta chord, change that mapping. [Minuet virtual text setup](https://github.com/milanglacier/minuet-ai.nvim#virtual-text-setup)

The comparison is based on primary documentation and inspection of this checkout. No model was downloaded and completion latency and acceptance were not benchmarked on this Mac.
