---
name: velvet-addon-developer
description: Develop, debug, and implement custom Lua addons and configurations for the Velvet terminal multiplexer. Use when creating notifications, background tasks, custom window overlays, or extending keybindings and user interfaces in Velvet.
---

# Velvet Addon Developer

## Overview

Velvet is a fully scriptable terminal multiplexer inspired by tmux and neovim. While its core terminal engine is written in C, nearly all interface composition, window management, event routing, and configurations are handled in Lua via Velvet's rich C-exposed APIs and standard libraries.

This skill equips you with the precise knowledge, reference guides, design patterns, and boilerplate templates required to build and integrate robust, non-blocking Velvet addons.

---

## Getting Started

Velvet looks for its primary configuration file at `$HOME/.config/velvet/init.lua` on startup. 

### Recommended Structure for Custom Addons
To keep your configuration maintainable, separate your addons into individual files in your `.config/velvet/` directory and import them within your `init.lua`:

```
$HOME/.config/velvet/
├── init.lua
├── notification_addon.lua
└── background_task_addon.lua
```

Inside your `$HOME/.config/velvet/init.lua`:
```lua
-- 1. Load default presets
require('velvet.presets.dwm').setup({ prefix = "<C-x>" })

-- 2. Import your custom addons
local notifications = require('notification_addon')
local background_tasks = require('background_task_addon')

-- 3. Initialize or test them
notifications.notify("Velvet Configuration Loaded!", "success")
```

---

## Detailed Reference Guides

To keep context usage lean, the detailed technical specifications are distributed across three focused reference files. Read them on demand depending on the user's requirements:

### 1. [C API Reference](references/api_reference.md)
* **When to read:** When you need exact function signatures, return values, parameters, or event argument schemas for core structures under `vv.api.*` (such as `process_spawn`, `window_create`, or `get_screen_geometry`).
* **Highlights:** Complete list of C functions, global events, and type definitions.

### 2. [Asynchronous Concurrency & State Guide](references/async_concurrency.md)
* **When to read:** When implementing non-blocking routines, polling workflows, timed loops, or background shell commands. It also covers how to persist addon states across hot-reloads (`vv.api.reload()`).
* **Highlights:** Robust non-blocking command execution helper, `vv.async.wait` patterns, and state preservation utilizing `velvet.runtime_storage`.

### 3. [UI Drawing & Window Animations](references/ui_and_animations.md)
* **When to read:** When building visual interfaces, notifications, floating status overlays, or popup menus.
* **Highlights:** Naked window creation, drawing and clearing screens, transparency/opacity blending, and leveraging `velvet.ui.animation` for sliding/springing animations.

---

## Bundled Templates (Assets)

This skill bundles fully functional, production-ready Lua templates that you can copy directly to jumpstart development:

* **[Notification Addon](assets/templates/notification_addon.lua):** Features non-blocking vertical stacking, status coloring, and sliding overshoot/spring window animations.
* **[Background Task Addon](assets/templates/background_task_addon.lua):** Features cron-style periodic execution, safe error boundaries, background process spawning, and reload-proof performance metrics tracking.
