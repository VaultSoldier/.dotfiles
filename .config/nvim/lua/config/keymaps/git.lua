local M = {}

-- Snacks positions diff items at the hunk header line (snacks.nvim #2721).
local function transform(item)
  if not (item.pos and item.block and item.block.hunks) then
    return item
  end
  for _, h in ipairs(item.block.hunks) do
    if h.line == item.pos[1] then
      local n = h.line -- new-file line of the hunk's first body line
      for _, line in ipairs(h.diff) do
        local c = line:sub(1, 1)
        if c == ' ' then
          n = n + 1
        elseif c == '+' or c == '-' then
          item.pos = { n, item.pos[2] or 0 }
          break
        end
      end
      break
    end
  end
  return item
end

function M.InitGlobal(map)
  local snacks = require 'snacks'
  local picker = snacks.picker

  -- Git --
  map('n', '<leader>gb', picker.git_branches, { desc = '[b]ranches' })
  map('n', '<leader>gl', picker.git_log, { desc = '[l]og' })
  map('n', '<leader>gL', picker.git_log_line, { desc = '[L]og line' })
  map('n', '<leader>gs', picker.git_status, { desc = '[G]it [S]tatus' })
  map('n', '<leader>gS', picker.git_stash, { desc = '[G]it [S]tash' })
  map('n', '<leader>gf', picker.git_log_file, { desc = '[G]it Log [F]ile' })

  map('n', '<leader>gd', function()
    local current = vim.api.nvim_buf_get_name(0)
    local rel = current
    local root = vim.fn.systemlist({ 'git', 'rev-parse', '--show-toplevel' })[1]
    root = root and vim.fs.normalize(root) or ''
    if root ~= '' and current:sub(1, #root + 1) == root .. '/' then
      rel = current:sub(#root + 2)
    end

    picker.git_diff {
      sort = { fields = { 'pinned:desc', 'score:desc', 'file', 'idx' } },
      transform = function(item)
        item.pinned = item.file == rel and 1 or 0
        return transform(item)
      end,
    }
  end, { desc = '[G]it [D]iff, current file first' })

  map('n', '<leader>gD', function()
    picker.git_diff { transform = transform }
  end, { desc = '[G]it [D]iff' })

  map({ 'n', 'v' }, '<leader>gB', function()
    snacks.gitbrowse()
  end, { desc = '[G]it [B]rowse' })
end

-- Buffer-local git operations (gitsigns): only meaningful with an attached buffer
function M.Init(map)
  local gitsigns = require 'gitsigns'

  -- toggle git
  map('n', '<leader>tb', gitsigns.toggle_current_line_blame, { desc = '[b] git show blame line' })
  map('n', '<leader>tD', gitsigns.preview_hunk_inline, { desc = '[D] git show deleted' })

  -- git hunk
  map('n', '<leader>hs', gitsigns.stage_hunk, { desc = 'git [s]tage hunk' })
  map('n', '<leader>hr', gitsigns.reset_hunk, { desc = 'git [r]eset hunk' })
  map('n', '<leader>hS', gitsigns.stage_buffer, { desc = 'git [S]tage buffer' })
  map('n', '<leader>hu', gitsigns.stage_hunk, { desc = 'git [u]ndo stage hunk' })
  map('n', '<leader>hR', gitsigns.reset_buffer, { desc = 'git [R]eset buffer' })
  map('n', '<leader>hp', gitsigns.preview_hunk, { desc = 'git [p]review hunk' })
  map('n', '<leader>hb', gitsigns.blame_line, { desc = 'git [b]lame line' })
  map('n', '<leader>hd', gitsigns.diffthis, { desc = 'git [d]iff against index' })

  map('n', '<leader>hD', function()
    gitsigns.diffthis '@'
  end, { desc = 'git [D]iff against last commit' })

  map('v', '<leader>hs', function()
    gitsigns.stage_hunk { vim.fn.line '.', vim.fn.line 'v' }
  end, { desc = 'git [s]tage hunk' })

  map('v', '<leader>hr', function()
    gitsigns.reset_hunk { vim.fn.line '.', vim.fn.line 'v' }
  end, { desc = 'git [r]eset hunk' })

  -- Navigation
  map('n', ']c', function()
    if vim.wo.diff then
      vim.cmd.normal { ']c', bang = true }
    else
      gitsigns.nav_hunk 'next'
    end
  end, { desc = 'Jump to next git [c]hange' })

  map('n', '[c', function()
    if vim.wo.diff then
      vim.cmd.normal { '[c', bang = true }
    else
      gitsigns.nav_hunk 'prev'
    end
  end, { desc = 'Jump to previous git [c]hange' })
end

return M
