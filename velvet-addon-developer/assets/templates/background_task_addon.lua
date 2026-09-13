--[[
Velvet Background Task Addon Template
Place this file in your Velvet configuration directory (e.g. $HOME/.config/velvet/background_task_addon.lua)
and load it in your init.lua using:
local tasks = require('background_task_addon')

-- Example 1: Run a background check every 60 seconds
tasks.schedule_interval("git-fetch", 60000, function()
  local code, stdout, stderr = tasks.exec_command({"git", "fetch", "--all"})
  if code == 0 then
    vv.log("Git fetch succeeded", "info")
  else
    vv.log("Git fetch failed: " .. stderr, "error")
  end
end)
--]]

local async = require('velvet.async')
local storage = require('velvet.runtime_storage')

local M = {}

-- Load task metrics from runtime storage to survive reloads, or initialize empty
local task_metrics = storage.get('velvet_background_tasks_metrics') or {
  run_count = 0,
  successful_runs = 0,
  failed_runs = 0,
  last_runs = {}
}

local function save_metrics()
  storage.set('velvet_background_tasks_metrics', task_metrics)
end

--- Non-blocking background shell execution helper.
--- @param cmd string[] The program and arguments to run (e.g. {"curl", "-s", "https://api.github.com"})
--- @param opts? velvet.api.process.spawn_options Optional working directory or environment table
--- @return integer exit_code The process exit code (0 for success)
--- @return string stdout Captured standard output
--- @return string stderr Captured standard error
function M.exec_command(cmd, opts)
  local pid = vv.api.process_spawn(cmd, opts)
  local stdout = {}
  local stderr = {}
  
  -- Increase tracking metrics
  task_metrics.run_count = task_metrics.run_count + 1
  save_metrics()
  
  while true do
    -- Wait until the process issues output or finishes
    local reg, res = async.wait('process_output', 'process_exited')
    
    if res.event == 'process_output' and res.data.id == pid then
      if res.data.channel == 'stdout' then
        table.insert(stdout, res.data.output)
      elseif res.data.channel == 'stderr' then
        table.insert(stderr, res.data.output)
      end
    elseif res.event == 'process_exited' and res.data.id == pid then
      local code = res.data.exit_code
      
      -- Update statistics
      if code == 0 then
        task_metrics.successful_runs = task_metrics.successful_runs + 1
      else
        task_metrics.failed_runs = task_metrics.failed_runs + 1
      end
      
      local cmd_str = type(cmd) == 'table' and table.concat(cmd, " ") or tostring(cmd)
      task_metrics.last_runs[cmd_str] = {
        time = os.date('%Y-%m-%d %H:%M:%S'),
        exit_code = code,
        success = (code == 0)
      }
      save_metrics()
      
      return code, table.concat(stdout), table.concat(stderr)
    end
  end
end

--- Set up a periodic background operation.
--- @param name string Unique identifier for the background scheduler
--- @param interval_ms integer The polling time in milliseconds (e.g. 10000 for 10s)
--- @param callback fun() Function to run periodically
function M.schedule_interval(name, interval_ms, callback)
  async.run(function()
    vv.log("Scheduling background task '" .. name .. "' every " .. (interval_ms / 1000) .. "s", "info")
    
    -- Loop runs indefinitely as long as the server remains active
    while true do
      -- Execute the task and swallow unhandled exceptions safely
      local ok, err = xpcall(callback, debug.traceback)
      if not ok then
        vv.log("Error in background task '" .. name .. "': " .. tostring(err), "error")
      end
      
      -- Sleep for the specified duration using non-blocking wait
      async.wait(interval_ms)
    end
  end)
end

--- Get historical stats on your background tasks
--- @return table metrics
function M.get_metrics()
  return task_metrics
end

return M
