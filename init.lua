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

local session_dirs = {
  notes = os.getenv("HOME") .. "/Documents/notes",
  dotfiles = os.getenv("HOME") .. "/Projects/dotfiles",
}

rex.bind("cmd+t", function()
  local dir = session_dirs[rex.session.view{}.label]
  if not dir then
    return false
  end
  rex.session.new_window{
    layout = rex.layout.block{
      flavor = "com.superlogical.terminal.shell",
      options = { cwd = dir },
    },
  }
  return true
end)
