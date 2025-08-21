local async = {}

--- Task implementation for async operations
--- @class fff.Task
local Task = {}
Task.__index = Task

function Task:new(executor)
  local self = setmetatable({}, Task)
  self._executor = executor
  return self
end

function Task:map(mapper)
  return Task:new(function(resolve, reject)
    self._executor(function(result)
      local success, mapped_result = pcall(mapper, result)
      if success then
        if mapped_result and type(mapped_result.map) == 'function' then
          -- Result is another task, chain it
          mapped_result._executor(resolve, reject)
        else
          resolve(mapped_result)
        end
      else
        reject(mapped_result)
      end
    end, reject)
  end)
end

function Task:catch(error_handler)
  return Task:new(function(resolve, reject)
    self._executor(resolve, function(err)
      local success, result = pcall(error_handler, err)
      if success then
        if result and type(result.map) == 'function' then
          -- Result is another task, chain it
          result._executor(resolve, reject)
        else
          resolve(result)
        end
      else
        reject(result)
      end
    end)
  end)
end

function Task:schedule()
  return Task:new(function(resolve, reject)
    vim.schedule(function()
      self._executor(resolve, reject)
    end)
  end)
end

async.task = {}

function async.task.new(executor)
  return Task:new(executor)
end

function async.task.all(tasks)
  return Task:new(function(resolve, reject)
    if #tasks == 0 then
      return resolve({})
    end

    local results = {}
    local completed = 0
    local failed = false

    for i, task in ipairs(tasks) do
      task._executor(function(result)
        if failed then return end
        results[i] = result
        completed = completed + 1
        if completed == #tasks then
          resolve(results)
        end
      end, function(err)
        if not failed then
          failed = true
          reject(err)
        end
      end)
    end
  end)
end

return async