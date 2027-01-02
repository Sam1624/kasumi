# Команды IPC

## IPC

```sh
qs ipc call dashboard toggle          # закрепить/открепить дашборд
qs ipc call dashboard open 1          # вкладка: 0 обзор, 1 медиа, 2 система, 3 задачи, 4 настройки
qs ipc call notifications toggle      # центр уведомлений
qs ipc call notifications toggleDnd
qs ipc call notifications clear
qs ipc call lock lock                 # заблокировать экран (или scripts/lock.sh)
qs ipc call lock preview              # посмотреть экран блокировки без блокировки
qs ipc call binds toggle              # шпаргалка по биндам
qs ipc call launcher toggle           # лаунчер; links | windows — сразу на этой вкладке
qs ipc call launcher search "fire"    # открыть с поиском
qs ipc call power toggle              # меню питания, управление с клавиатуры
qs ipc call settings open display     # окно настроек на разделе (pages — список)
qs ipc call settings search "blur"    # окно настроек с поиском
qs ipc call settings toggle | close
qs ipc call media toggle | next | previous
qs ipc call picker pick               # пипетка с историей
qs ipc call osd trigger volume        # volume | brightness | caps | num | layout
qs ipc call todo add "Купить хлеб"
qs ipc call todo list
qs ipc call i18n set en               # язык интерфейса: en | ru (list — доступные)
qs ipc call shell reload | restart | bounds   # разработка
```

В дашборде: `1`–`5` или `Ctrl + Tab` переключают вкладки, `Esc` открепляет панель.

`qs ipc call rightSide toggle` оставлен для совместимости со старыми биндами.
