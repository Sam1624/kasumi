# IPC

```sh
qs ipc call dashboard toggle          # pin/unpin the dashboard
qs ipc call dashboard open 1          # tab: 0 overview, 1 media, 2 system, 3 tasks, 4 settings
qs ipc call notifications toggle      # notification centre
qs ipc call notifications toggleDnd
qs ipc call notifications clear
qs ipc call lock lock                 # lock the screen (or scripts/lock.sh)
qs ipc call lock preview              # preview the lock screen without locking
qs ipc call binds toggle              # keybind cheatsheet
qs ipc call launcher toggle           # launcher; links | windows — open on that tab
qs ipc call launcher search "fire"    # open with a search
qs ipc call power toggle              # power menu, keyboard-driven
qs ipc call settings open display     # settings window on a section (pages — list them)
qs ipc call settings search "blur"    # settings window with a search
qs ipc call settings toggle | close
qs ipc call media toggle | next | previous
qs ipc call picker pick               # colour picker with history
qs ipc call osd trigger volume        # volume | brightness | caps | num | layout
qs ipc call todo add "Buy bread"
qs ipc call todo list
qs ipc call i18n set en               # UI language: en | ru (list — available)
qs ipc call shell reload | restart | bounds   # development
```

In the dashboard: `1`–`5` or `Ctrl + Tab` switch tabs, `Esc` unpins the panel.

`qs ipc call rightSide toggle` is kept for compatibility with old binds.
