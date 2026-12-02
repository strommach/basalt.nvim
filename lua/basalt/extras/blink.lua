-- Opt-in extra: blink.cmp replaces Basalt's built-in completion module.
return {
  plugins = {
    {
      src = 'saghen/blink.cmp',
      version = vim.version.range('1.*'),
      event = { 'InsertEnter', 'CmdlineEnter' },
      opts = {
        keymap = { preset = 'default' },
        appearance = { nerd_font_variant = 'mono' },
        completion = {
          documentation = { auto_show = true, auto_show_delay_ms = 200 },
        },
        sources = {
          default = { 'lsp', 'path', 'snippets', 'buffer' },
        },
      },
    },
  },
}
