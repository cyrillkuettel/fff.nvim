-- Configuration access module
local config = {}

-- This will be set by the main module after setup
config._internal = {}

function config.get()
  return config._internal
end

-- Direct access to prebuilt_binaries config for download modules
setmetatable(config, {
  __index = function(_, key)
    return config._internal[key]
  end
})

return config