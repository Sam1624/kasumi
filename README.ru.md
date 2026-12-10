# kasumi

[English](README.md) | **Русский**

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Quickshell](https://img.shields.io/badge/Quickshell-QML-41cd52)](https://quickshell.org)
[![Hyprland](https://img.shields.io/badge/Hyprland-Lua%20config-58e1ff)](https://hyprland.org)

*kasumi* (по-японски «дымка») — конфиг [Quickshell](https://quickshell.org) для Hyprland: рамка экрана с баром,
выезжающие панели, уведомления, OSD и экран блокировки. Цвета берутся из wallust
(`~/.cache/wallust/colors.json`) и плавно перетекают при смене обоев.

Остальная моя настройка Hyprland (kitty, Neovim, rofi, wallust…) лежит в [dotfiles](https://github.com/Sam1624/dotfiles).

![Бар](docs/screenshots/bar.png)

<table>
  <tr>
    <td valign="top"><img src="docs/screenshots/dashboard-0.png" alt="Обзор"></td>
    <td valign="top"><img src="docs/screenshots/dashboard-1.png" alt="Медиа"></td>
    <td valign="top"><img src="docs/screenshots/dashboard-2.png" alt="Система"></td>
  </tr>
  <tr>
    <td valign="top"><img src="docs/screenshots/dashboard-3.png" alt="Задачи"></td>
    <td valign="top"><img src="docs/screenshots/dashboard-4.png" alt="Настройки"></td>
    <td valign="top"><img src="docs/screenshots/notifications.png" alt="Центр уведомлений" width="60%"></td>
  </tr>
</table>

![Экран блокировки](docs/screenshots/lockscreen.jpg)
![Шпаргалка по биндам](docs/screenshots/cheatsheet.png)

## Зависимости

Обязательные:

- [Quickshell](https://quickshell.org) (команда `qs`)
- [Hyprland](https://hyprland.org) с Lua-конфигом
- [wallust](https://codeberg.org/explosion-mental/wallust) — палитра из обоев
  (без `~/.cache/wallust/colors.json` используются цвета по умолчанию)
- PipeWire, NetworkManager (`nmcli`), UPower
- шрифт JetBrainsMono Nerd Font

Для отдельных функций:

| Пакет | Для чего |
| --- | --- |
| `brightnessctl` | яркость, OSD яркости |
| `bluez-utils` (`bluetoothctl`) | плитка Bluetooth |
| `hyprsunset` | ночной свет |
| `cava` | спектр в медиа-пилюле |
| `grim`, `slurp`, `wl-clipboard` | скриншот области из меню питания |
| `libnotify` (`notify-send`) | уведомления о скриншотах и т. п. |
| `curl` | погода ([wttr.in](https://wttr.in)) и тексты песен ([LRCLIB](https://lrclib.net)) |
| `python3` | батарея мыши ATK / VXE, проверка переводов |
| `hyprlock` | только если выключен встроенный экран блокировки |

Arch Linux:

```sh
yay -S quickshell hyprland wallust networkmanager upower pipewire ttf-jetbrains-mono-nerd \
       brightnessctl bluez-utils hyprsunset cava grim slurp wl-clipboard libnotify curl python
```

## Установка

```sh
# сохранить старый конфиг, если он есть
[ -d ~/.config/quickshell ] && mv ~/.config/quickshell ~/.config/quickshell.bak

git clone https://github.com/Sam1624/kasumi ~/.config/quickshell
qs        # пробный запуск из терминала
```

Автозапуск в Hyprland (`autostart.lua`):

```lua
hl.on("hyprland.start", function()
	hl.exec_cmd("uwsm app -- quickshell")   -- или просто "qs", если без uwsm
	-- блокировка по простою и перед сном через встроенный экран блокировки
	hl.exec_cmd([[uwsm app -- swayidle -w timeout 300 '~/.config/quickshell/scripts/lock.sh' before-sleep '~/.config/quickshell/scripts/lock.sh']])
end)
```

Батарея беспроводной мыши ATK / VXE (необязательно) требует доступа к hidraw:

```sh
sudo cp ~/.config/quickshell/scripts/udev/70-atk-mouse.rules /etc/udev/rules.d/
sudo udevadm control --reload && sudo udevadm trigger --subsystem-match=hidraw
```

## Настройка

Всё, что предполагается менять, собрано в [`config/Config.qml`](config/Config.qml).
Личные значения лучше не писать туда, а положить в `config/user.json`
(он в .gitignore, применяется на лету, `~/` раскрывается):

```sh
cp ~/.config/quickshell/config/user.example.json ~/.config/quickshell/config/user.json
```

```json
{
    "avatarPath": "~/Pictures/avatar.png",
    "musicDefaultArts": ["~/Pictures/covers/1.png", "~/Pictures/covers/2.png"]
}
```

Картинки в комплекте не идут: аватар и обложки по умолчанию пустые, пока вы не
укажете свои файлы (до этого показывается иконка-заглушка).
Так можно переопределить любое свойство из `Config.qml`. Первым делом стоит поправить:

| Параметр | Что это |
| --- | --- |
| `avatarPath` | аватар в дашборде и на экране блокировки |
| `musicDefaultArts` | обложки, когда плеер не отдаёт свою |
| `weatherLocation` | город для погоды (пусто — по IP) |
| `bindsFile` | файл биндов Hyprland для шпаргалки (формат `hl.bind(...)`) |
| `screenshotDir` | куда сохранять скриншоты |
| `useBuiltinLock`, `lockPamConfig` | встроенный экран блокировки и PAM-сервис |
| `language` | язык интерфейса (пусто — системная локаль) |

Цвета и размеры — в [`theme/Theme.qml`](theme/Theme.qml).

## Структура

```
shell.qml        точка входа: какие окна создаются
config/          Config — пользовательские настройки (город, аватар, команды…)
i18n/            переводы интерфейса: en.json (эталон), ru.json
theme/           Theme — дизайн-токены; WallustColors — палитра
state/           PopupState — какие панели открыты (hover + закрепление);
                 LockState, BarTooltip, DevState
services/        синглтоны с данными, без UI:
                 Audio, Backlight, BatteryInfo, BluetoothInfo, Wifi,
                 SystemStats, Weather, Time, HostInfo, KeyboardLayout, LockKeys,
                 Notifications, Session, NightLight, Caffeine, AgentActivity,
                 Media, Lyrics, Cava, Processes, Todo, Pomodoro,
                 ColorPicker, Keybinds, Wallpaper, MouseBattery, Persist, I18n
components/      переиспользуемые элементы: BarPill, Ear, StyledText, Card,
                 IconButton, QuickTile, QuickSlider, Sparkline, CoverArt,
                 BlurredArt, WaveSeek, PlayButton, EqBars, Watch, DebugFrame…
modules/
  bar/           верхний бар, его виджеты (widgets/) и окно подсказок
  frame/         кромки рамки и скруглённые углы экрана
  dashboard/     дашборд под часами: шапка, вкладки «Обзор», «Медиа»,
                 «Система», «Задачи», «Настройки», карточки (cards/)
  notifications/ центр уведомлений, тосты, карточка уведомления
  session/       меню питания у левой кромки
  osd/           OSD громкости, яркости, Caps/Num Lock и раскладки
  lock/          экран блокировки (ext-session-lock + PAM)
  cheatsheet/    шпаргалка по биндам Hyprland
  dev/           IPC для разработки
scripts/         lock.sh, lint.sh, format.sh, i18n-check.py, хуки git
```

Импорты идут через модуль `qs` (корень конфига): `import qs.services`,
`import qs.components` и т. д. Виджеты не опрашивают систему сами — они
только отображают свойства сервисов. Сервисы, которые что-то опрашивают,
работают, только пока их кто-то показывает (`Watch { target: Cava; when: … }`).

## Управление

| Где | Действие |
| --- | --- |
| Часы | наведение — дашборд (прячется сам, когда курсор уходит) |
| Кнопка-скрепка в шапке дашборда | закрепить дашборд |
| Карандаш в шапке (на «Обзоре») | скрыть ряды карточек и поменять их порядок |
| CPU / RAM / температура | подсказка при наведении, клик — вкладка «Система» |
| Медиа-пилюля (пока играет) | ЛКМ — пауза, СКМ — дальше, ПКМ — вкладка «Медиа», колесо — громкость плеера |
| Правая кромка / колокольчик | центр уведомлений (ЛКМ по колокольчику — закрепить, ПКМ — «Не беспокоить») |
| Значки рядом с колокольчиком | активные «Не засыпать», «Ночной свет», микрофон |
| Левая кромка | меню питания (выход/рестарт/выключение — вторым нажатием) |
| Рабочие столы | клик — перейти, колесо — соседний стол, значок 󰘸 — scratchpad |
| Плитки Wi‑Fi / Bluetooth | клик — вкл/выкл, стрелка или ПКМ — список сетей / устройств |
| Погода | клик — переключить на почасовой прогноз |

Задачи: `!`, `!!`, `!!!` — приоритет; `@сегодня`, `@завтра`, `@пт`, `@25.12` — срок.
Порядок меняется перетаскиванием за ручку справа.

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
qs ipc call media toggle | next | previous
qs ipc call picker pick               # пипетка с историей
qs ipc call osd trigger volume        # volume | brightness | caps | num | layout
qs ipc call todo add "Купить хлеб"
qs ipc call todo list
qs ipc call i18n set en               # язык интерфейса: en | ru (list — доступные)
qs ipc call shell reload | restart | bounds   # разработка
```

В дашборде: `1`–`5` или `Ctrl+Tab` переключают вкладки, `Esc` открепляет панель.

## Языки

Интерфейс переведён на русский и английский. Язык выбирается во вкладке
«Настройки» дашборда; по умолчанию берётся из `Config.language`, а если там
пусто — из системной локали. Строки лежат в `i18n/<код>.json`, правки
применяются на лету. Как добавить язык или новую строку — в
[i18n/README.md](i18n/README.md); `scripts/i18n-check.py` показывает
недостающие и непереведённые ключи.

## Hyprland

Панели анимируются самим Quickshell, поэтому анимацию слоёв для них лучше
выключить, иначе Hyprland накладывает на выезд своё затухание:

```lua
hl.layer_rule({
	name = "quickshell-no-anim",
	match = { namespace = "^qs-.*" },
	no_anim = true,
})
```

## Разработка

- `scripts/lint.sh [файлы]` — qmllint с модулями `qs.*`.
- `scripts/install-hooks.sh` — pre-commit хук: линтит изменённые файлы и
  проверяет, что все ключи переводов есть в `i18n/en.json`.
- `scripts/i18n-check.py [--fix]` — сверка переводов с кодом.
- `scripts/format.sh [файлы]` — qmlformat.
- Горячая перезагрузка Quickshell не подхватывает новые сервисы и новые
  встроенные `component X:` в уже загруженных файлах — после таких правок
  нужен перезапуск: `qs -p ~/.config/quickshell kill`, затем
  `setsid -f qs -p ~/.config/quickshell -d`.

Идеи для дальнейшего развития — в [IDEAS.md](IDEAS.md).

`qs ipc call rightSide toggle` оставлен для совместимости со старыми биндами.

## Благодарности

- [Quickshell](https://quickshell.org) — сам фреймворк
- [wallust](https://codeberg.org/explosion-mental/wallust) — цвета из обоев
- [wttr.in](https://wttr.in) — погода, [LRCLIB](https://lrclib.net) — синхронизированные тексты
- [cava](https://github.com/karlstav/cava) — спектр
- Протокол батареи мыши подсмотрен в Wireless-Device-Battery-Monitor

## Лицензия

[MIT](LICENSE)
