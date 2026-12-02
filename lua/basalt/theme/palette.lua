-- Volcanic basalt dark palette: obsidian surfaces, warm ash text, mineral accents.
return {
  none = 'NONE',

  -- Surfaces (darkest -> lightest)
  bg0 = '#121316', -- obsidian (floats / darker chrome)
  bg1 = '#17191d', -- primary editor background
  bg2 = '#1e2127', -- elevated surface (statusline, cursorline, pmenu)
  bg3 = '#282c34', -- visual selection, active accents
  bg4 = '#363b47', -- borders, indent guides, inactive selection

  -- Foregrounds
  fg0 = '#e6e4de', -- bright ash (primary text)
  fg1 = '#c5c3bc', -- secondary text
  fg2 = '#8c909c', -- muted labels, line numbers
  fg3 = '#5d6370', -- comments, non-text

  -- Mineral & ember accents
  red = '#e06c75', -- errors, deletions, coral
  orange = '#d99162', -- constants, numbers, ember
  yellow = '#e0bc75', -- warnings, types, pyrite
  green = '#8fb573', -- strings, additions, lichen/moss
  cyan = '#70b3b3', -- hints, escapes, mineral teal
  blue = '#7aa2d4', -- functions, info, slate blue
  purple = '#b392d4', -- keywords, amethyst

  -- Subtle tinted backgrounds (diffs, diagnostics, search)
  diff_add = '#1f2d22',
  diff_change = '#202938',
  diff_delete = '#312024',
  diff_text = '#2b3a52',

  diag_err = '#2d1e22',
  diag_warn = '#2d271c',
  diag_info = '#1d2733',
  diag_hint = '#1c2b2c',

  search = '#3d3523',
  inc_search = '#d99162',
}
