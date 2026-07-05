# Velvet C API Reference

A structured reference guide to the low-level functions and event structures exposed by the Velvet C engine under the `vv.api.*` namespace.

## Table of Contents
1. [Screen and Server Management](#1-screen-and-server-management)
2. [Window Management](#2-window-management)
3. [Process Management](#3-process-management)
4. [Utility Functions](#4-utility-functions)
5. [Event Types and Arguments](#5-event-types-and-arguments)
6. [Type Definitions](#6-type-definitions)

---

## 1. Screen and Server Management

### `vv.api.get_screen_geometry()`
* **Description:** Retrieves the total width and height of the multiplexer terminal screen.
* **Returns:** `velvet.api.screen.geometry`

### `vv.api.get_servernames()`
* **Description:** Returns a list of all running velvet server names.
* **Returns:** `string[]`

### `vv.api.get_servername()`
* **Description:** Retrieves the name of the current velvet server.
* **Returns:** `string`

### `vv.api.quit()`
* **Description:** Quits the velvet server, killing all active windows and client processes.
* **Returns:** `nil`

### `vv.api.reload()`
* **Description:** Programmatically triggers a soft reload of the Velvet Lua VM, resourcing configuration files while preserving open windows.
* **Returns:** `nil`

---

## 2. Window Management

### `vv.api.window_create(options)`
* **Description:** Creates a "naked" (custom) window that is written/drawn entirely via the Lua API.
* **Parameters:** `options` (`velvet.api.window.create_options`, optional)
* **Returns:** `integer` (The newly created window's ID)

### `vv.api.window_create_process(cmd, options)`
* **Description:** Spawns a process and connects its I/O directly to a new multiplexer window.
* **Parameters:**
  * `cmd` (`string|string[]`): Command or list of arguments to execute.
  * `options` (`velvet.api.window.create_options`, optional)
* **Returns:** `integer` (The window's ID)

### `vv.api.window_close(win_id)`
* **Description:** Closes the specified window, killing any process associated with it.
* **Parameters:** `win_id` (`integer`)

### `vv.api.get_windows()`
* **Description:** Returns a list of all active window IDs.
* **Returns:** `integer[]`

### `vv.api.get_focused_window()`
* **Description:** Returns the ID of the currently focused window.
* **Returns:** `integer`

### `vv.api.set_focused_window(win_id)`
* **Description:** Sets terminal focus to the specified window.
* **Parameters:** `win_id` (`integer`)

### `vv.api.window_is_valid(win_id)`
* **Description:** Checks if a window ID refers to an active, valid window.
* **Returns:** `boolean`

### `vv.api.window_is_lua(win_id)`
* **Description:** Checks if the window is a naked Lua-drawn window (returns true) or process-backed (returns false).
* **Returns:** `boolean`

### `vv.api.window_write(win_id, text)`
* **Description:** Writes text (supporting standard VT-compatible ANSI escape sequences) directly to a naked window's backing emulator.
* **Parameters:**
  * `win_id` (`integer`)
  * `text` (`string`): Supports ANSI colors, cursor positioning, clear screen (`\x1b[2J`), etc.

### `vv.api.window_get_geometry(win_id)`
* **Description:** Returns the window's position (left/top) and dimensions (width/height).
* **Returns:** `velvet.api.rect`

### `vv.api.window_set_geometry(win_id, geometry)`
* **Description:** Positions and resizes the window.
* **Parameters:**
  * `win_id` (`integer`)
  * `geometry` (`velvet.api.rect`)

### `vv.api.window_set_z_index(win_id, z)`
* **Description:** Sets the Z-index layering position for rendering composite windows. Refer to `vv.z_hint` for target layers.
* **Parameters:**
  * `win_id` (`integer`)
  * `z` (`integer`)

### `vv.api.window_get_z_index(win_id)`
* **Returns:** `integer`

### `vv.api.window_set_hidden(win_id, hidden)`
* **Parameters:**
  * `win_id` (`integer`)
  * `hidden` (`boolean`)

### `vv.api.window_get_hidden(win_id)`
* **Returns:** `boolean`

### `vv.api.window_set_alpha(win_id, alpha)`
* **Description:** Sets the window opacity (0.0 to 1.0). If less than 1.0, automatically sets transparency mode to 'all' if it was 'none'.
* **Parameters:**
  * `win_id` (`integer`)
  * `alpha` (`number`): Floating point 0.0 to 1.0.

### `vv.api.window_get_alpha(win_id)`
* **Returns:** `number`

### `vv.api.window_set_transparency_mode(win_id, mode)`
* **Parameters:**
  * `win_id` (`integer`)
  * `mode` (`velvet.api.transparency_mode`)

### `vv.api.window_get_transparency_mode(win_id)`
* **Returns:** `velvet.api.transparency_mode`

### `vv.api.window_set_dim_factor(win_id, factor)`
* **Description:** Set dimming factor (0.0 to 1.0). Higher factor means more dimmed.
* **Parameters:**
  * `win_id` (`integer`)
  * `factor` (`number`)

### `vv.api.window_get_dim_factor(win_id)`
* **Returns:** `number`

### `vv.api.window_set_title(win_id, title)`
* **Parameters:**
  * `win_id` (`integer`)
  * `title` (`string`)

### `vv.api.window_get_title(win_id)`
* **Returns:** `string|nil`

### `vv.api.window_set_drawing_color(win_id, brush, color)`
* **Description:** Sets rendering brush color directly. Extremely fast compared to parsing SGR sequences.
* **Parameters:**
  * `win_id` (`integer`)
  * `brush` (`'foreground'|'background'`)
  * `color` (`velvet.api.rgb_color`)

### `vv.api.window_set_cursor_position(win_id, pos)`
* **Parameters:**
  * `win_id` (`integer`)
  * `pos` (`velvet.api.coordinate`): 1-indexed `{ row = r, col = c }`

### `vv.api.window_get_cursor_position(win_id)`
* **Returns:** `velvet.api.coordinate`

---

## 3. Process Management

### `vv.api.process_spawn(cmd, options)`
* **Description:** Spawns a background process completely detached from any multiplexer window. I/O is routed through the standard `'process.output'` and `'process.exited'` events.
* **Parameters:**
  * `cmd` (`string|string[]`): Binary and optional argument list.
  * `options` (`velvet.api.process.spawn_options`, optional)
* **Returns:** `integer` (The process ID, pid)

### `vv.api.process_kill(id)`
* **Description:** Kills the process with the given process ID.
* **Parameters:** `id` (`integer`)

### `vv.api.process_stdin_write(id, text)`
* **Description:** Writes text to the stdin of the specified process.
* **Parameters:**
  * `id` (`integer`)
  * `text` (`string`)

### `vv.api.process_stdin_close(id)`
* **Description:** Closes the stdin pipe of the process.
* **Parameters:** `id` (`integer`)

---

## 4. Utility Functions

### `vv.api.schedule_after(delay, func)`
* **Description:** Schedules a Lua function to run on the event loop after `delay` milliseconds.
* **Parameters:**
  * `delay` (`integer`): Delay in milliseconds.
  * `func` (`function`): Callback function.
* **Returns:** `integer` (Cancellation ID)

### `vv.api.schedule_cancel(cancellation_id)`
* **Description:** Cancels an active scheduled callback before it runs.
* **Parameters:** `cancellation_id` (`integer`)

### `vv.api.get_current_tick()`
* **Description:** Retrieves the current tick count (uptime) in milliseconds.
* **Returns:** `integer`

### `vv.api.clipboard_set(text)`
* **Description:** Copies text to the system clipboard.
* **Parameters:** `text` (`string`)

### `vv.api.string_display_width(string)`
* **Description:** Measures display width of a UTF-8 string considering wide/double-width glyphs.
* **Returns:** `integer`

---

## 5. Event Types and Arguments

Subscribe to these events using `vv.events.create_group(name, clear)`. Note that in event group callback tables, event names with `.` have their dots replaced with `_` (e.g., `window.created` maps to `window_created`).

### `on_key` (maps to `on_key`)
* **Trigger:** A key was pressed globally.
* **Args:** `velvet.api.window.key_event`

### `window.created` (maps to `window_created`)
* **Trigger:** A new window was spawned.
* **Args:** `{ win_id = integer }`

### `window.closed` (maps to `window_closed`)
* **Trigger:** A window was closed and destroyed.
* **Args:** `{ win_id = integer }`

### `window.output` (maps to `window_output`)
* **Trigger:** A process-backed window received stdout/stderr output.
* **Args:** `{ win_id = integer }`

### `window.resized` (maps to `window_resized`)
* **Trigger:** A window was resized.
* **Args:** `{ win_id = integer, old_size = velvet.api.rect, new_size = velvet.api.rect }`

### `window.focus_changed` (maps to `window_focus_changed`)
* **Trigger:** Focus transitioned to a different window.
* **Args:** `{ old_focus = integer, new_focus = integer }`

### `screen.resized` (maps to `screen_resized`)
* **Trigger:** The host terminal resized.
* **Args:** `{ old_size = velvet.api.screen.geometry, new_size = velvet.api.screen.geometry }`

### `process.output` (maps to `process_output`)
* **Trigger:** A background process (spawned via `process_spawn`) generated stdout or stderr data.
* **Args:** `{ id = integer, output = string, channel = 'stdout'|'stderr' }`

### `process.exited` (maps to `process_exited`)
* **Trigger:** A background process finished executing.
* **Args:** `{ id = integer, exit_code = integer }`

---

## 6. Type Definitions

### `velvet.api.screen.geometry`
```lua
{
  width = integer,
  height = integer
}
```

### `velvet.api.rect`
```lua
{
  left = integer,
  top = integer,
  width = integer,
  height = integer
}
```

### `velvet.api.coordinate`
```lua
{
  row = integer,
  col = integer
}
```

### `velvet.api.window.key_event`
```lua
{
  codepoint = integer,            -- Unicode codepoint
  alternate_codepoint = integer,  -- Shifted codepoint (if shift was held)
  name = string,                  -- Key name, e.g., 'ENTER', 'F1', 'a'
  event_type = 'press'|'repeat'|'release',
  modifiers = {
    shift = boolean,
    alt = boolean,
    control = boolean,
    super = boolean,
    hyper = boolean,
    meta = boolean
  }
}
```
