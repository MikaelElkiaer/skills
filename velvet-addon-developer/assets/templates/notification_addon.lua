--[[
Velvet Notification Addon Template
Place this file in your Velvet configuration directory (e.g. $HOME/.config/velvet/notification_addon.lua)
and load it in your init.lua using:
local notification = require('notification_addon')
notification.notify("Velvet Config Reloaded!", "info")
--]]

local async = require('velvet.async')
local anim = require('velvet.ui.animation')
local winapi = require('velvet.window')

local M = {}

-- Store open notification windows to stack them cleanly
local active_notifications = {}
local default_timeout = 3000
local widget_width = 36
local widget_height = 4

-- Level-to-color configuration
local colors = {
  info = { border = 'blue', text = 'white' },
  success = { border = 'green', text = 'green' },
  warning = { border = 'yellow', text = 'yellow' },
  error = { border = 'red', text = 'red' }
}

-- Re-layout all active notifications so they stack vertically
local function restack()
  local sz = vv.api.get_screen_geometry()
  for idx, item in ipairs(active_notifications) do
    local target_top = 2 + (idx - 1) * (widget_height + 1)
    local target_geom = {
      left = sz.width - widget_width - 2,
      top = target_top,
      width = widget_width,
      height = widget_height
    }
    
    -- Animate the window smoothly to its new stack height
    async.run(function()
      anim.animate(item.win.id, target_geom, 200, { easing_function = anim.easing.spring })
    end)
  end
end

--- Push a new visual notification to the multiplexer window.
--- @param message string The message content to show
--- @param level? 'info'|'success'|'warning'|'error' Logging and styling level (default 'info')
--- @param timeout? integer Optional expiration delay in ms (default 3000, set to 0 to make persistent)
function M.notify(message, level, timeout)
  level = level or 'info'
  timeout = timeout or default_timeout
  local theme = colors[level] or colors.info
  
  local sz = vv.api.get_screen_geometry()
  
  -- Create window off-screen to the right
  local start_top = 2 + (#active_notifications) * (widget_height + 1)
  local start_geom = {
    left = sz.width,
    top = start_top,
    width = widget_width,
    height = widget_height
  }
  
  -- Target position (slid in from the right)
  local target_geom = {
    left = sz.width - widget_width - 2,
    top = start_top,
    width = widget_width,
    height = widget_height
  }
  
  local win = winapi.create()
  win:set_geometry(start_geom)
  win:set_z_index(vv.z_hint.popup)
  win:set_frame_enabled(true)
  win:set_frame_color(theme.border)
  win:set_alpha(0.9)
  win:set_cursor_visible(false)
  
  win:clear()
  win:set_cursor(2, 2)
  win:set_foreground_color(theme.text)
  win:draw(message)
  
  local item = { win = win, closed = false }
  table.insert(active_notifications, item)
  
  -- Run lifecycle asynchronous thread
  async.run(function()
    -- Ensure clean closure
    async.defer(function()
      if not item.closed then
        item.closed = true
        win:close()
        -- Remove from tracking table and restack
        for i, v in ipairs(active_notifications) do
          if v == item then
            table.remove(active_notifications, i)
            break
          end
        end
        restack()
      end
    end)
    
    -- Slide-in animation
    anim.animate(win.id, target_geom, 350, { easing_function = anim.easing.overshoot })
    
    if timeout > 0 then
      async.wait(timeout)
      
      -- Slide-out animation before closing
      local exit_geom = vv.deepcopy(win:get_geometry())
      exit_geom.left = sz.width -- Slide off to the right
      anim.animate(win.id, exit_geom, 250, { easing_function = anim.easing.linear })
    else
      -- If persistent, wait until the window is destroyed externally
      while win:valid() do
        async.wait(1000)
      end
    end
  end)
end

return M
