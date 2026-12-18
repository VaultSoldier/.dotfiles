return {
  'nvim-lualine/lualine.nvim',
  dependencies = {
    'nvim-tree/nvim-web-devicons',
  },
  config = function()
    require('lualine').setup {
      -- Configuration below
      sections = {
        lualine_c = {
          {
            function()
              local buf = vim.api.nvim_get_current_buf()
              return vim.b[buf].term_title or require('config.keymaps.terminal').TermName(buf)
            end,
            cond = function()
              return vim.bo[vim.api.nvim_get_current_buf()].buftype == 'terminal'
            end,
          },
          {
            'filename',
            path = 1,
            cond = function()
              return vim.bo[vim.api.nvim_get_current_buf()].buftype ~= 'terminal'
            end,
          },
          {
            require('nvim-possession').status,
            cond = function()
              return require('nvim-possession').status() ~= nil
            end,
          },
        },
      },
    }
  end,
}
