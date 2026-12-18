return {
  'folke/todo-comments.nvim',
  cmd = { 'TodoTelescope' },
  event = 'VeryLazy',
  opts = {},
  init = function()
    require 'config.keymaps.todo'
  end,
}
