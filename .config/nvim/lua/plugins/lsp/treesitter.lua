return { -- Highlight, edit, and navigate code
  'nvim-treesitter/nvim-treesitter',
  config = function()
    local parsers = {
      'python',
      'dart',
      'go',
      'nix',
      'c',
      'bash',
      'diff',
      'terraform',
      'javascript',
      'javadoc',
      'html',
      'json',
      'css',
      'ini',
      'lua',
      'luadoc',
      'desktop',
      'markdown',
      'markdown_inline',
      'dockerfile',
      'gitcommit',
      'git_rebase',
      'gitignore',
      'query',
      'vim',
      'vimdoc',
      'yaml',
      'toml',
    }
    local filetypes = vim.list_extend(vim.deepcopy(parsers), { 'sh', 'yaml.ansible' })
    local ft_to_lang = { sh = 'bash' }

    require('nvim-treesitter').install(parsers)
    vim.api.nvim_create_autocmd('FileType', {
      pattern = filetypes,
      callback = function(args)
        local ft = vim.bo[args.buf].filetype
        local lang = ft_to_lang[ft] or vim.treesitter.language.get_lang(ft)
        if lang then
          pcall(vim.treesitter.start, args.buf, lang)
        end
      end,
    })
  end,
}
