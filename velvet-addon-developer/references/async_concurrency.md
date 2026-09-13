# Velvet Asynchronous Programming & Concurrency

Velvet features a highly powerful coroutine-based asynchronous scheduler (`vv.async`), allowing complex event orchestration, non-blocking tasks, and hot-reloadable runtime storage.

## Table of Contents
1. [Core Async Scheduler (`vv.async.run`)](#1-core-async-scheduler-vvasyncrun)
2. [Asynchronous Waiting (`vv.async.wait`)](#2-asynchronous-waiting-vvasyncwait)
3. [Resource Cleanup (`vv.async.defer`)](#3-resource-cleanup-vvasyncdefer)
4. [Non-blocking Background Command Runner](#4-non-blocking-background-command-runner)
5. [Preserving State Across Reloads (`velvet.runtime_storage`)](#5-preserving-state-across-reloads-velvetruntime_storage)

---

## 1. Core Async Scheduler (`vv.async.run`)

In Velvet, all asynchronous workflows must be wrapped in a coroutine managed by `vv.async.run(func, ...)`. This enables non-blocking linear control flow, allowing you to use synchronous-looking code for timeouts, event waiting, and process monitoring.

```lua
local async = require('velvet.async')

-- Start an asynchronous routine
async.run(function()
  vv.log("Asynchronous block started")
  -- Add non-blocking calls here...
end)
```

---

## 2. Asynchronous Waiting (`vv.async.wait`)

`vv.async.wait(...)` pauses the current coroutine until one of the specified events is fired or a timeout is reached.

### Signatures
* `reg, result = vv.async.wait(event1, event2, ..., timeout_ms)`

### Parameters
* **Events:** String names of Velvet events (e.g., `'screen_resized'`, `'process_output'`, `'window_closed'`).
* **Timeout:** Optional integer (in milliseconds). If specified, the coroutine will wake up automatically when the timeout expires.

### Return Values
* `reg`: The specific event or object that woke the coroutine, or `nil` on timeout.
* `result`: A table containing `{ event = event_name, data = event_args }`, or the string `'timeout'` on timeout.

### Usage Example
```lua
async.run(function()
  -- Wait up to 5 seconds or until a window is closed
  local reg, res = async.wait('window_closed', 5000)
  
  if res == 'timeout' then
    vv.log("No window was closed during the last 5 seconds.", 'info')
  else
    vv.log("Window " .. res.data.win_id .. " was closed!", 'info')
  end
end)
```

---

## 3. Resource Cleanup (`vv.async.defer`)

When a coroutine is cancelled (e.g., if a window is closed or during a config reload), you can ensure resource cleanup (like closing child windows or releasing timers) by using `vv.async.defer(fn)`. Defer operates in LIFO order (last in, first out).

```lua
async.run(function()
  local win = require('velvet.window').create()
  
  -- Automatically close the window if this coroutine completes or is cancelled
  async.defer(function()
    win:close()
  end)
  
  while win:valid() do
    -- Perform periodic updates
    async.wait(1000)
  end
end)
```

---

## 4. Non-blocking Background Command Runner

By combining `vv.api.process_spawn` and `vv.async.wait`, you can execute shell commands, collect their outputs, and receive their status codes programmatically without ever blocking the user interface or input loop.

### Robust Command Helper
```lua
local async = require('velvet.async')

--- Spawns a background command and returns exit code, stdout, and stderr.
--- @param cmd string[] The program and arguments to run
--- @param opts? table Optional environment/directory settings
--- @return integer exit_code
--- @return string stdout
--- @return string stderr
local function run_command(cmd, opts)
  local pid = vv.api.process_spawn(cmd, opts)
  local stdout = {}
  local stderr = {}
  
  while true do
    -- Wait specifically for output from processes, or completion
    local reg, res = async.wait('process.output', 'process.exited')
    
    if res.name == 'process.output' and res.data.id == pid then
      if res.data.channel == 'stdout' then
        table.insert(stdout, res.data.output)
      elseif res.data.channel == 'stderr' then
        table.insert(stderr, res.data.output)
      end
    elseif res.name == 'process.exited' and res.data.id == pid then
      return res.data.exit_code, table.concat(stdout), table.concat(stderr)
    end
  end
end

-- Example Usage: Fetch current external IP address in background
async.run(function()
  vv.log("Fetching IP in background...", 'info')
  local code, out, err = run_command({"curl", "-s", "https://api.ipify.org"})
  if code == 0 then
    vv.log("External IP is: " .. out, 'info')
  else
    vv.log("Failed to fetch IP: " .. err, 'error')
  end
end)
```

---

## 5. Preserving State Across Reloads (`velvet.runtime_storage`)

Hot reloads (via `<prefix>R` or `vv.api.reload()`) tear down the Lua VM and rebuild it to apply configuration changes immediately. To preserve state (such as task histories, window layouts, or configurations) across hot-reloads, use `velvet.runtime_storage`.

### Core Functions
* `storage = require('velvet.runtime_storage')`
* `storage.set(name, tbl)`: Stores a table under a key. This table is serialized to C state on hot-reload.
* `tbl = storage.get(name)`: Retrieves the saved table, or returns `nil`.

### Pattern for Stateful Addons
```lua
local storage = require('velvet.runtime_storage')

-- Retrieve existing state, or initialize with defaults on first boot
local state = storage.get('my_addon_state') or {
  count = 0,
  task_history = {}
}

-- Ensure state changes are saved back to the storage system
local function increment()
  state.count = state.count + 1
  storage.set('my_addon_state', state)
end
```
Notice that when `init.lua` is re-evaluated during a reload, your state is automatically restored from the engine!
