# Velvet UI Drawing & Animations

This guide explains how to design custom visual widgets, floating overlays, status bars, and animate them dynamically inside the Velvet multiplexer.

## Table of Contents
1. [Creating Custom Lua Windows](#1-creating-custom-lua-windows)
2. [Drawing and Printing Content](#2-drawing-and-printing-content)
3. [Window Colors and Styling](#3-remember-styling)
4. [Transparency and Opacity Blending](#4-transparency-and-opacity-blending)
5. [Sizing and Positioning Elements](#5-sizing-and-positioning-elements)
6. [Animating UI Elements (`velvet.ui.animation`)](#6-animating-ui-elements-velvetuianimation)

---

## 1. Creating Custom Lua Windows

Custom UIs in Velvet are drawn inside "naked" Lua windows. Unlike standard process-backed windows, naked windows do not execute any external processes; instead, they act as blank terminal screens that you can draw on directly via Lua.

```lua
local winapi = require('velvet.window')

-- Create a naked window
local win = winapi.create()

-- Basic window configuration
win:set_title("My Widget")
win:set_cursor_visible(false) -- Hide terminal cursor
```

---

## 2. Drawing and Printing Content

To write text or apply terminal formatting to a window, use `win:draw(str)`. This method handles standard ANSI escape codes, color changes, and carriage control.

### Core Drawing Operations
* `win:clear()`: Resets the window's character buffer.
* `win:set_cursor(col, row)`: Places the drawing cursor at specific coordinates (1-indexed).
* `win:draw(text)`: Outputs text to the window.

```lua
-- Simple drawing pattern
win:clear()
win:set_cursor(2, 2)
win:draw("Hello, Velvet!")
```

### Formatting with Escape Codes
You can embed VT-100/VT-220 compatible escape codes:
* `win:draw("\x1b[2J\x1b[H")`: Full clear and home.
* `win:draw("\x1b[1mBold Text\x1b[0m")`: Underline or weight styling.

---

## 3. Window Colors and Styling

You can set terminal foreground and background colors using either palette index names (e.g., `'red'`, `'bright_blue'`) or hex codes (e.g., `'#ff00ff'`).

```lua
-- Named palette colors
win:set_foreground_color('blue')
win:set_background_color('black')

-- Hex RGB colors
win:set_foreground_color('#00ffea')
win:set_background_color('#11111b')

-- Clearing colors (revert to user's terminal default)
win:clear_foreground_color()
win:clear_background_color()
```

---

## 4. Transparency and Opacity Blending

Velvet supports sophisticated composite transparency blending. This allows widgets and notification overlays to appear semi-transparently on top of other windows.

### Transparency Modes
* `'none'`: Complete solid rendering (alpha blends are ignored).
* `'clear'`: Alpha blending applies only to cells with *no* explicit background color.
* `'all'`: Alpha blending applies to *all* cells, rendering the entire window semi-transparent.

```lua
-- Create a semi-transparent floating widget
win:set_alpha(0.85) -- 85% opacity
win:set_transparency_mode('all')
```

---

## 5. Sizing and Positioning Elements

When positioning custom windows, you must coordinate coordinates (left, top) and dimensions (width, height) on the screen.

```lua
local sz = vv.api.get_screen_geometry()

-- Position window in the bottom-right corner of the terminal
local width = 30
local height = 5
win:set_geometry({
  left = sz.width - width - 2,
  top = sz.height - height - 1,
  width = width,
  height = height
})
```

---

## 6. Animating UI Elements (`velvet.ui.animation`)

Velvet includes a built-in animation system under `velvet.ui.animation` that allows you to smoothly transition window geometry (movement and size adjustments) over time using advanced easing curves.

### Easing Functions
* `animation.easing.linear`: Standard constant-speed movement.
* `animation.easing.spring`: A physics-based spring-back elastic movement.
* `animation.easing.overshoot`: Accelerates past the target slightly before settling into place (perfect for notifications).

### `animation.animate(win_id, target_rect, duration_ms, options)`
* **Parameters:**
  * `win_id` (`integer`): The ID of the window to animate.
  * `target_rect` (`velvet.api.rect`): The final destination and dimension coordinates.
  * `duration_ms` (`integer`): Total duration in milliseconds.
  * `options` (`table`, optional): `{ easing_function = fn, ms_per_frame = integer }`

### Complete Animated Notification Slide-In Example
```lua
local async = require('velvet.async')
local anim = require('velvet.ui.animation')
local winapi = require('velvet.window')

local function show_notification(message)
  local sz = vv.api.get_screen_geometry()
  
  -- Create notification window off-screen to the right
  local start_geom = { left = sz.width, top = 2, width = 32, height = 4 }
  -- Final position: slid into the screen
  local target_geom = { left = sz.width - 34, top = 2, width = 32, height = 4 }
  
  local notify_win = winapi.create()
  notify_win:set_geometry(start_geom)
  notify_win:set_z_index(vv.z_hint.popup)
  notify_win:set_frame_enabled(true)
  notify_win:set_frame_color('cyan')
  notify_win:set_alpha(0.9)
  notify_win:set_cursor_visible(false)
  
  notify_win:clear()
  notify_win:set_cursor(2, 2)
  notify_win:draw(message)
  
  -- Run the slide animation and close timer asynchronously
  async.run(function()
    async.defer(function() notify_win:close() end)
    
    -- Slide in with an elastic overshoot bounce
    anim.animate(notify_win.id, target_geom, 400, { easing_function = anim.easing.overshoot })
    
    -- Display for 3 seconds
    async.wait(3000)
    
    -- Slide out of screen before closing
    anim.animate(notify_win.id, start_geom, 300, { easing_function = anim.easing.linear })
  end)
end

-- Trigger
async.run(function()
  show_notification("New Email Received!")
end)
```
Notice that by using `async.run` and `async.defer`, the window will be automatically cleaned up even if the session is reloaded while the notification is visible!
