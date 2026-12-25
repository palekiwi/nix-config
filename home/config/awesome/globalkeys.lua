local gears = require("gears")
local awful = require("awful")
local naughty = require("naughty")

local capslock = require('widgets.capslock')
local mic = require('widgets.mic')

require("globals")
local screen_roles = require("screen_roles")

local function resize_fake_screen(delta)
  -- Get the ultrawide screen pair
  local layout = screen_roles.get_screen_layout()

  -- Check if we have a split ultrawide pair
  local left_screen = layout.ultrawide_left
  local right_screen = layout.ultrawide_right

  if not (left_screen and right_screen) then
    return -- No ultrawide pair found, nothing to resize
  end

  -- Get geometries with nil checks
  local left_geo = left_screen.geometry
  local right_geo = right_screen.geometry

  if not (left_geo and right_geo) then
    return -- Geometry not available
  end

  -- screen1 (main) = right screen, screen2 (secondary) = left screen
  local screen1 = right_screen
  local screen2 = left_screen

  local geo1 = screen1.geometry
  local geo2 = screen2.geometry

  if not (geo1 and geo2) then
    return -- Geometry not available
  end

  if screen1.fake_resize and screen2.fake_resize then
    screen1:fake_resize(geo1.x - delta, geo1.y, geo1.width + delta, geo1.height)
    screen2:fake_resize(geo2.x, geo2.y, geo2.width - delta, geo2.height)
  end
end

local function remove_fake_screen_fullscreen()
  if screen.count() ~= 2 then
    return
  end

  -- Get total geometry
  local geo1 = screen[1].geometry
  local geo2 = screen[2].geometry
  local min_x = math.min(geo1.x, geo2.x)
  local full_width = geo1.width + geo2.width
  local height = geo1.height
  local y = geo1.y

  -- Remove the fake screen (screen 2)
  screen[2].fake_remove(screen[2])

  -- Resize screen 1 to take full width
  screen[1]:fake_resize(min_x, y, full_width, height)
end

local function set_clients_opacity(m, opacity)
  for _, x in ipairs(mouse.screen.selected_tag:clients()) do
    if x ~= m then
      x.opacity = opacity
    end
  end
end

local function undim_clients()
  for _, x in ipairs(mouse.screen.selected_tag:clients()) do
    x.opacity = 1
  end
end

local function toggle_layout()
  if awful.layout.getname() == LAYOUT_TILE_NAME then
    awful.layout.set(LAYOUT_MAX)
  else
    awful.layout.set(LAYOUT_BOTTOM)
  end
end

local function focus_by_master_offset(x, opacity)
  local master = awful.client.getmaster()

  if master then
    local name = master.first_tag.name
    if awful.client.next(x, master) then
      awful.client.focus.byidx(x, master)
    end
    if opacity then
      SET_OPACITY_FOR(name, opacity)
      set_clients_opacity(master, opacity)
    else
      SET_OPACITY_FOR(name, DEFAULT_INACTIVE_OPACITY)
      undim_clients()
    end
  end
end

local function focus_screen_by_role(preferred_role, fallback_role)
  local layout = screen_roles.get_screen_layout()

  -- Try to focus preferred role first
  local target_screen = layout[preferred_role]

  -- Fall back if preferred role not available
  if not target_screen and fallback_role then
    target_screen = layout[fallback_role]
  end

  -- Focus the screen if found
  if target_screen then
    awful.screen.focus(target_screen)
    if client.focus then
      client.focus:raise()
    end
    return true
  end

  return false -- No suitable screen found
end

local globalkeys = gears.table.join(
-- Focus screen 1
-- awful.key({ MODKEY }, "Return",
--     -- function() awful.screen.focus_relative(1) end,
--     function() awful.screen.focus(1) end,
--     { description = "focus primary screen", group = "screen" }),

-- Focus screen 2
-- awful.key({ MODKEY, "Control" }, "Return",
--   function() awful.screen.focus(2) end,
--   { description = "focus secondary screen", group = "screen" }),

-- Restore last client within current tag
  awful.key({ MODKEY }, "u",
    function()
      local list = awful.client.focus.history.list
      local current_tag = client.focus and client.focus.first_tag or nil
      if not current_tag then return end

      for i = 2, #list do
        local c = list[i]
        if c.first_tag == current_tag then
          client.focus = c
          c:raise()
          return
        end
      end
    end,
    { description = "last client", group = "tag" }),

  -- Restore client from a different tag
  awful.key({ MODKEY }, "e",
    function()
      ---if Urgent then
      ---  Urgent:jump_to()
      ---  Urgent = nil
      ---  naughty.destroy_all_notifications()
      ---else
      local list = awful.client.focus.history.list
      local current_tag = client.focus and client.focus.first_tag or nil
      if not current_tag then return end
      local screen = awful.screen.focused()

      for i = 2, #list do
        local c = list[i]
        if c.first_tag ~= current_tag and c.first_tag.screen == screen then
          client.focus = c

          local t = client.focus and client.focus.first_tag or nil
          if t then
            t:view_only()
          end

          c:raise()

          return
        end
      end
    end,
    { description = "go back", group = "tag" }),

  awful.key({ MODKEY, "Shift" }, "e",
    function()
      local c = client.focus
      if not c or not c.name then return end

      local function fields(x)
        local rest = x.name and x.name:match("^[^:]+:(.+)$")
        if not rest then return end
        local project, repo = rest:match("^([^:]+):([^:]+)$")
        if project then return project, repo end
        return rest
      end

      local function find(class, session, repo)
        local function match(x)
          if x == c or not x.valid or x.class ~= class then return false end
          local s, r = fields(x)
          return s == session and r == repo
        end
        for _, x in ipairs(awful.client.focus.history.list) do
          if match(x) then return x end
        end
        for _, x in ipairs(client.get()) do
          if match(x) then return x end
        end
      end

      local session = fields(c)
      if not session or (c.class ~= "agent" and c.class ~= "host") then return end

      local target
      if c.class == "agent" then
        target = find("host", session)
        if not target then
          awful.spawn.easy_async({ "sesh", "list", "-c", "-j" }, function(out)
            local home = os.getenv("HOME") .. "/"
            local configured = {}
            for name, path in out:gmatch('"Name":"([^"]*)","Path":"([^"]*)"') do
              if name:gsub("[.:]", "_") == session then
                return awful.spawn({ "kitty", "--class", "host", "-e", "sesh", "connect", name })
              end
              if path:sub(1, #home) == home then
                configured[#configured + 1] = { name = name, rel = path:sub(#home + 1) }
              end
            end
            local function resolve(path)
              local rel = path:match("^/home/[^/]+/(.+)$")
              if not rel then return end
              rel = rel:gsub("^worktrees/", "code/")
              local best
              for _, e in ipairs(configured) do
                if (rel == e.rel or rel:sub(1, #e.rel + 1) == e.rel .. "/")
                  and (not best or #e.rel > #best.rel) then
                  best = e
                end
              end
              return best
            end
            awful.spawn.easy_async({ "ssh", "-o", "BatchMode=yes", "-o", "ConnectTimeout=2",
              "agent-vm", "tmux", "list-windows", "-t", "'" .. session .. "'",
              "-F", "'#{window_active} #{@pi_workdir}'" }, function(windows)
              local active, first
              for flag, path in windows:gmatch("([01]) ?([^\n]*)") do
                if path ~= "" then
                  if flag == "1" then active = path end
                  first = first or path
                end
              end
              local entry = (active and resolve(active)) or (first and resolve(first))
              if not entry then
                local prefix = session:match("^[^/]+/[^/]+")
                for _, e in ipairs(configured) do
                  if e.name == prefix then entry = e end
                end
              end
              if not entry then
                return naughty.notify({ title = "counterpart", text = "no host repo for: " .. session })
              end
              local repo = entry.rel:match("^code/(.+)$") or entry.name
              local open = find("host", session, repo)
              if open then return open:jump_to() end
              awful.spawn({ "kitty", "--class", "host", "-e", "tmux",
                "new-session", "-A", "-s", session .. "/" .. repo, "-c", home .. entry.rel,
                ";", "set-option", "@project", session,
                ";", "set-option", "@repo", repo })
            end)
          end)
        end
      else
        target = find("agent", session)
        if not target then
          awful.spawn({ "kitty", "--class", "agent", "-e", "ssh", "agent-vm", "-t",
            "sesh connect '" .. session .. "'" })
        end
      end
      if target then target:jump_to() end
    end,
    { description = "host <-> vm counterpart", group = "tag" }),

  awful.key({ MODKEY }, "Escape",
    function()
      naughty.destroy_all_notifications()
    end,
    { description = "Dismiss all notifications", group = "awesome" }
  ),


  -- Focus left screen
  awful.key({ MODKEY }, "n",
    function()
      focus_screen_by_role("ultrawide_left", "secondary")
    end,
    { description = "Focus left screen", group = "screen" }
  ),

  awful.key({ MODKEY, "Control" }, "n",
    function()
      focus_by_master_offset(1, nil)
      toggle_layout()
    end,
    { description = "toggle reading mode off", group = "client" }
  ),

  -- Focus Master
  -- awful.key({ MODKEY }, "e",
  --     function()
  --         -- focus_by_master_offset(1, nil)
  --         awful.screen.focus_relative(1)
  --         if client.focus then client.focus:raise() end
  --     end,
  --     { description = "focus master", group = "client" }),

  -- awful.key({ MODKEY, "Control" }, "e",
  --     function()
  --         focus_by_master_offset(1, 0)
  --         -- toggle_layout()
  --         -- awful.layout.set(LAYOUT_CENTER)
  --     end,
  --     { description = "focus master", group = "client" }),

  -- Focus right screen
  awful.key({ MODKEY }, "i",
    function()
      focus_screen_by_role("ultrawide_right", "primary")
    end,
    { description = "Focus right screen", group = "screen" }),

  awful.key({ MODKEY, "Control" }, "i",
    function()
      focus_by_master_offset(-1)
      toggle_layout()
    end,
    { description = "Focus 3rd client", group = "client" }),

  --[[
    awful.key({ MODKEY, "Control" }, "y",
        function()
            if awful.layout.getname() ~= LAYOUT_BOTTOM_NAME then
                awful.layout.set(LAYOUT_BOTTOM)
            else
                awful.layout.set(LAYOUT_MAX)
            end

            for _, x in ipairs(mouse.screen.selected_tag:clients()) do
                if not x.floating then
                    x.opacity = 1
                end
            end
        end,
        { description = "Horizontal split", group = "client" }),
    ---]]

  awful.key({ MODKEY }, "Tab",
    function()
      local screen = awful.screen.focused()

      if #screen.tiled_clients < 2 then
        local c = awful.client.restore()
        -- Focus restored client
        if c then
          c:raise()
        end
      end
      awful.client.focus.byidx(1)
      for _, x in ipairs(mouse.screen.selected_tag:clients()) do
        if not x.floating then
          x.opacity = 1
        end
      end
    end, { description = "focus next by index", group = "client" }),
  awful.key({ MODKEY, "Control" }, "Tab",
    function()
      local screen = awful.screen.focused()

      if #screen.tiled_clients < 2 then
        local c = awful.client.restore()
        -- Focus restored client
        if c then
          c:raise()
        end
      end
      awful.client.focus.byidx(1)
      for _, x in ipairs(mouse.screen.selected_tag:clients()) do
        if not x.floating then
          x.opacity = 1
        end
      end
    end, { description = "focus next by index", group = "client" }),

  -- navigation with arrows
  -- awful.key({ MODKEY }, "Down",
  --     function()
  --         awful.client.focus.bydirection("down")
  --         if client.focus then client.focus:raise() end
  --     end,
  --     { description = "focus down", group = "client" }),

  -- awful.key({ MODKEY, "Shift" }, "Down",
  --     function()
  --         awful.client.swap.bydirection("down")
  --     end),

  -- awful.key({ MODKEY }, "Down",
  --     function()
  --         awful.client.focus.bydirection("down")
  --         if client.focus then client.focus:raise() end
  --     end),

  -- awful.key({ MODKEY }, "Up",
  --     function()
  --         awful.client.focus.bydirection("up")
  --         if client.focus then client.focus:raise() end
  --     end),

  -- awful.key({ MODKEY, "Shift" }, "Up",
  --     function()
  --         awful.client.swap.bydirection("up")
  --     end),

  -- awful.key({ MODKEY }, "Left",
  --     function()
  --         awful.client.focus.bydirection("left")
  --         if client.focus then client.focus:raise() end
  --     end),

  -- awful.key({ MODKEY, "Shift" }, "Left",
  --     function()
  --         awful.client.swap.bydirection("left")
  --     end),

  -- awful.key({ MODKEY }, "Right",
  --     function()
  --         awful.client.focus.bydirection("right")
  --         if client.focus then client.focus:raise() end
  --     end
  -- ),

  -- awful.key({ MODKEY, "Shift" }, "Right",
  --     function()
  --         awful.client.swap.bydirection("right")
  --     end),

  -- awful.key({ MODKEY }, "u", function()
  --         --awful.layout.set(LAYOUT_CENTER)
  --         --focus_by_master_offset(0, BACKDROP_OPACITY)
  --         if awful.layout.getname() ~= LAYOUT_CENTER_NAME then
  --             awful.layout.set(LAYOUT_CENTER)
  --         else
  --             awful.layout.set(LAYOUT_MAX)
  --         end

  --     end,
  --     { description = "toggle reading mode on", group = "client" }
  -- ),

  -- awful.key({ MODKEY }, "o",
  --     function()
  --         if awful.layout.getname() ~= LAYOUT_TILE_NAME then
  --             awful.layout.set(LAYOUT_TILE)
  --         else
  --             awful.layout.set(LAYOUT_CENTER)
  --         end
  --     end, { description = "Toggle centerwork/tile", group = "client" }
  -- ),

  -- Focus external screen
  awful.key({ MODKEY }, ",",
    function()
      focus_screen_by_role("external", "secondary")
    end,
    { description = "Focus external screen", group = "screen" }),

  awful.key({ MODKEY, "Shift" }, "n",
    function()
      resize_fake_screen(FAKE_RESIZE_DELTA)
    end, { description = "Resize main fake screen up", group = "global" }
  ),

  awful.key({ MODKEY, "Control", "Shift" }, "i",
    function()
      remove_fake_screen_fullscreen()
    end, { description = "Resize main fake screen up", group = "global" }
  ),

  awful.key({ MODKEY, "Shift" }, "o",
    function()
      resize_fake_screen(-FAKE_RESIZE_DELTA)
    end, { description = "Resize main fake screen down", group = "global" }
  ),

  awful.key({ MODKEY, "Control" }, ",",
    function()
      awful.tag.incnmaster(1, nil, true)
    end, { description = "increase the number of master clients", group = "layout" }
  ),

  awful.key({ MODKEY, "Control" }, ".",
    function() awful.tag.incnmaster(-1, nil, true) end,
    { description = "increase the number of master clients", group = "layout" }
  ),

  -- Swap with next
  awful.key({ MODKEY, "Shift" }, "Tab",
    function() awful.client.swap.byidx(1) end,
    { description = "swap with next client by index", group = "client" }
  ),

  -- Swap with previous
  awful.key({ MODKEY, "Shift", "Control" }, "Tab",
    function() awful.client.swap.byidx(-1) end,
    { description = "swap with previous client by index", group = "client" }
  ),

  -- Reload/Quit
  awful.key({ MODKEY, "Control" }, "q", awesome.restart,
    { description = "reload awesome", group = "awesome" }
  ),

  awful.key({ MODKEY, "Shift" }, "q", awesome.quit,
    { description = "quit awesome", group = "awesome" }
  ),

  -- Master size
  awful.key({ MODKEY, "Control", "Shift" }, "o",
    function()
      awful.tag.incmwfact(0.05)

      -- Automatically switch from tiled to centered layout when the master window factor crosses a threshold
      -- if awful.layout.getname() == LAYOUT_TILE_NAME then
      --   local fct = mouse.screen.selected_tag.master_width_factor
      --   if fct > 0.70 then
      --     awful.layout.set(LAYOUT_CENTER)
      --     awful.tag.incmwfact(-0.25)
      --   end
      -- end
    end,
    { description = "increase master width factor", group = "layout" }
  ),

  awful.key({ MODKEY, "Control", "Shift" }, "n",
    function()
      awful.tag.incmwfact(-0.05)

      -- Automatically switch from centered to tiled layout when the master window factor crosses a threshold
      -- local fct = mouse.screen.selected_tag.master_width_factor
      -- if awful.layout.getname() == LAYOUT_CENTER_NAME then
      --     if fct < 0.50 then
      --         awful.layout.set(LAYOUT_TILE)
      --         awful.tag.incmwfact(0.25)
      --     end
      -- end
    end,
    { description = "decrease master width factor", group = "layout" }
  ),

  awful.key({ MODKEY, "Control" }, "h",
    function()
      if awful.layout.getname() == LAYOUT_TILE_NAME then
        awful.layout.set(LAYOUT_MAX)
      else
        awful.layout.set(LAYOUT_TILE)
      end
      for _, x in ipairs(mouse.screen.selected_tag:clients()) do
        if not x.floating then
          x.opacity = 1
        end
      end
    end,
    { description = "Toggle vertical tile layout", group = "layout" }
  )
)

globalkeys = gears.table.join(globalkeys, capslock.key, mic.keys)

return globalkeys
