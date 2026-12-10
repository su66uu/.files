rex.action({
  name = "new_named_session",
  title = "New Named Session",
  run = function()
    local name = rex.ui.input({ title = "New Workspace", placeholder = "Workspace name" })
    name = name and name:match("^%s*(.-)%s*$")
    if not name or name == "" then return end

    local session = assert(rex.call("session.create", {
      label = name,
      initial_windows = {{ layout = rex.layout.block({ flavor = "com.superlogical.terminal.shell" }) }},
    }))
    rex.client.queue("session.select", { session_id = session.session_id })
  end,
})

-- Workspaces
rex.bind("ctrl+b>shift+n", "new_named_session")
rex.bind("ctrl+b>shift+r", "session.rename")
rex.bind("ctrl+b>s", "session.switch")
rex.unbind("cmd+k", "session.switch")
rex.bind("ctrl+b>g", "session.switch")

-- Tabs
rex.bind("ctrl+b>c", "client.tab.new")
rex.bind("ctrl+b>n", "client.tab.next")
rex.bind("ctrl+b>p", "client.tab.previous")
rex.bind("ctrl+b>,", "client.tab.rename")
rex.bind("ctrl+b>shift+7", "client.mode.enter", { name = "confirm_close_tab", once = true })
rex.bind("ctrl+b>1", "client.tab.goto", { index = 1 })
rex.bind("ctrl+b>2", "client.tab.goto", { index = 2 })
rex.bind("ctrl+b>3", "client.tab.goto", { index = 3 })
rex.bind("ctrl+b>4", "client.tab.goto", { index = 4 })
rex.bind("ctrl+b>5", "client.tab.goto", { index = 5 })
rex.bind("ctrl+b>6", "client.tab.goto", { index = 6 })
rex.bind("ctrl+b>7", "client.tab.goto", { index = 7 })
rex.bind("ctrl+b>8", "client.tab.goto", { index = 8 })
rex.bind("ctrl+b>9", "client.tab.goto", { index = 9 })

-- Panes
rex.bind("ctrl+b>shift+'", "pane.split", { direction = "down" })
rex.bind("ctrl+b>shift+5", "pane.split", { direction = "right" })
rex.bind("ctrl+b>left", "pane.focus", { direction = "left" })
rex.bind("ctrl+b>right", "pane.focus", { direction = "right" })
rex.bind("ctrl+b>up", "pane.focus", { direction = "up" })
rex.bind("ctrl+b>down", "pane.focus", { direction = "down" })
rex.bind("ctrl+b>z", "pane.zoom")
rex.bind("ctrl+b>x", "client.mode.enter", { name = "confirm_close_pane", once = true })

-- Copy mode and terminal input
rex.bind("ctrl+b>[", "pane.copy_mode.enter")
rex.bind("ctrl+b>ctrl+l", "pane.send_key", { key = "ctrl+c" })
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })

-- Close confirmation
rex.mode("confirm_close_pane", { exclusive = true })
rex.mode("confirm_close_tab", { exclusive = true })
rex.bind("confirm_close_pane/y", "pane.close")
rex.bind("confirm_close_pane/n", "client.mode.exit")
rex.bind("confirm_close_tab/y", "client.tab.close")
rex.bind("confirm_close_tab/n", "client.mode.exit")
