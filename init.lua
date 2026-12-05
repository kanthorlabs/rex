local function write(data)
  return function()
    rex.block.call("com.superlogical.terminal", "write", { data = data })
    return true
  end
end

rex.bind("alt+left", write("\27b"))
rex.bind("alt+right", write("\27f"))
rex.bind("cmd+left", write("\1"))
rex.bind("cmd+right", write("\5"))
rex.bind("shift+enter", write("\n"))

rex.bind("shift+cmd+left", "client.tab.move.backward")
rex.bind("shift+cmd+right", "client.tab.move.forward")

rex.bind("ctrl+shift+left", "pane.focus.left")
rex.bind("ctrl+shift+right", "pane.focus.right")
rex.bind("ctrl+shift+up", "pane.focus.up")
rex.bind("ctrl+shift+down", "pane.focus.down")

rex.bind("cmd+d", "pane.split.right")
rex.bind("shift+cmd+d", "pane.split.down")
rex.bind("cmd+w", "pane.close")

local function read_session_dirs()
  local dirs = {}
  local config_dir = debug.getinfo(1, "S").source:gsub("^@", ""):match("^(.*)/[^/]*$")
  local file = io.open(config_dir .. "/sessions.conf", "r")
  if not file then
    return dirs
  end
  for line in file:lines() do
    local label, dir = line:match("^%s*([^#%s]%S*)%s+(.-)%s*$")
    if label then
      dirs[label] = dir:gsub("^~/", os.getenv("HOME") .. "/")
    end
  end
  file:close()
  return dirs
end

local session_dirs = read_session_dirs()

local function focused_pane_dir()
  local process = rex.block.call("com.superlogical.terminal", "process", {})
  return process and process.foreground and process.foreground.cwd
end

local function shell_in(dir)
  return rex.layout.block{
    flavor = "com.superlogical.terminal.shell",
    options = { cwd = dir },
  }
end

rex.action{
  name = "new_tab",
  title = "New Tab",
  run = function(ctx)
    local dir = session_dirs[rex.session.view{}.label] or focused_pane_dir()
    if not dir then
      rex.client.queue("client.tab.new")
      return
    end
    local created, err = rex.session.new_window{ layout = shell_in(dir) }
    if err ~= nil then error(err, 0) end
    rex.client.queue("session.select", { session_id = ctx.session_id, window_id = created.window_id })
  end,
}

rex.action{
  name = "new_session",
  title = "New Session",
  run = function()
    local dir = focused_pane_dir()
    if not dir then
      rex.client.queue("session.new")
      return
    end
    local created, err = rex.call("session.create", { initial_windows = { { layout = shell_in(dir) } } })
    if err ~= nil then error(err, 0) end
    rex.client.queue("session.select", { session_id = created.session_id })
  end,
}

rex.bind("cmd+t", "new_tab")
rex.bind("cmd+n", "new_session")
