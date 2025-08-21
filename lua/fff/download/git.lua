local async = require('fff.lib.async')

local git = {}

--- Get the current git version information
--- @return fff.Task
function git.get_version()
  return async.task.new(function(resolve, reject)
    -- Try to get git tag first
    vim.system({ 'git', 'describe', '--tags', '--exact-match' }, { text = true }, function(tag_process)
      if tag_process.code == 0 and tag_process.stdout then
        local tag = vim.trim(tag_process.stdout)
        
        -- Also get the SHA for this tag
        vim.system({ 'git', 'rev-parse', 'HEAD' }, { text = true }, function(sha_process)
          if sha_process.code == 0 and sha_process.stdout then
            local sha = vim.trim(sha_process.stdout)
            resolve({ tag = tag, sha = sha })
          else
            resolve({ tag = tag, sha = nil })
          end
        end)
      else
        -- Not on a tag, try to get just the SHA
        vim.system({ 'git', 'rev-parse', 'HEAD' }, { text = true }, function(sha_process)
          if sha_process.code == 0 and sha_process.stdout then
            local sha = vim.trim(sha_process.stdout)
            resolve({ tag = nil, sha = sha })
          else
            resolve({ tag = nil, sha = nil })
          end
        end)
      end
    end)
  end)
end

return git