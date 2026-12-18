return {
  'nvim-lualine/lualine.nvim',
  dependencies = {
    'nvim-tree/nvim-web-devicons',
  },
  config = function()
    require('lualine').setup {
      -- Configuration below
      options = {
        always_show_tabline = false,
      },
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
      tabline = {
        lualine_a = {
          {
            'tabs',
            mode = 1,
            path = 0,
            symbols = { modified = '●' },
            fmt = function(name, tab)
              local ok, devicons = pcall(require, 'nvim-web-devicons')
              if not ok or tab.file == '' then
                return name
              end
              local icon = devicons.get_icon(vim.fn.fnamemodify(tab.file, ':t'), vim.fn.fnamemodify(tab.file, ':e'), { default = true })
              return icon and (icon .. ' ' .. name) or name
            end,
          },
        },
      },
    }
  end,
}
