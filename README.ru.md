# kasumi

[English](README.md) | **Русский**

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Quickshell](https://img.shields.io/badge/Quickshell-QML-41cd52)](https://quickshell.org)
[![Hyprland](https://img.shields.io/badge/Hyprland-Lua%20config-58e1ff)](https://hyprland.org)

*kasumi* (по-японски «дымка») — конфиг [Quickshell](https://quickshell.org) для Hyprland: рамка экрана с баром,
выезжающие панели, уведомления, OSD, экран блокировки и [экран входа](#экран-входа). Цвета берутся из wallust
(`~/.cache/wallust/colors.json`) и плавно перетекают при смене обоев.

Остальная моя настройка Hyprland (kitty, Neovim, wallust…) лежит в [dotfiles](https://github.com/Sam1624/dotfiles).

**[Сайт и галерея](https://sam1624.github.io/kasumi/)** · [Релизы](https://github.com/Sam1624/kasumi/releases)

<a href="https://sam1624.github.io/kasumi/#tour"><img src="docs/screenshots/tour.jpg" alt="Двухминутный обзор kasumi"></a>
<p align="center"><sub><b><a href="https://sam1624.github.io/kasumi/#tour">Смотреть двухминутный обзор</a></b> на сайте: один дубль на настоящем ноутбуке, без звука.</sub></p>

<table>
  <tr>
    <td valign="top" width="50%"><img src="docs/gifs/dashboard.gif" alt="Дашборд"><br><sub>Дашборд: вкладки, задачи и быстрые настройки</sub></td>
    <td valign="top" width="50%"><img src="docs/gifs/launcher.gif" alt="Лаунчер"><br><sub>Лаунчер: ссылки, приложения, калькулятор</sub></td>
  </tr>
  <tr>
    <td valign="top"><img src="docs/gifs/settings.gif" alt="Окно настроек"><br><sub>Окно настроек</sub></td>
    <td valign="top"><img src="docs/gifs/colours.gif" alt="Новые обои перекрашивают оболочку"><br><sub>Новые обои — и оболочка берёт их цвета</sub></td>
  </tr>
</table>

![Бар](docs/screenshots/bar.png)

<table>
  <tr>
    <td valign="top"><img src="docs/screenshots/dashboard-0.png" alt="Обзор"><br><sub>Обзор</sub></td>
    <td valign="top"><img src="docs/screenshots/dashboard-1.png" alt="Медиа"><br><sub>Медиа</sub></td>
    <td valign="top"><img src="docs/screenshots/dashboard-2.png" alt="Система"><br><sub>Система</sub></td>
  </tr>
  <tr>
    <td valign="top"><img src="docs/screenshots/dashboard-3.png" alt="Задачи"><br><sub>Задачи</sub></td>
    <td valign="top"><img src="docs/screenshots/dashboard-4.png" alt="Быстрые настройки"><br><sub>Быстрые настройки</sub></td>
    <td valign="top"><img src="docs/screenshots/notifications.png" alt="Центр уведомлений" width="60%"><br><sub>Центр уведомлений</sub></td>
  </tr>
</table>

<table>
  <tr>
    <td><img src="docs/screenshots/launcher.png" alt="Лаунчер"><br><sub>Лаунчер</sub></td>
    <td><img src="docs/screenshots/launcher-links.png" alt="Вкладка ссылок"><br><sub>Вкладка ссылок</sub></td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/lockscreen.jpg" alt="Экран блокировки"><br><sub>Экран блокировки</sub></td>
    <td><img src="docs/screenshots/cheatsheet.png" alt="Шпаргалка по биндам"><br><sub>Шпаргалка по биндам</sub></td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/settings.png" alt="Окно настроек"><br><sub>Окно настроек</sub></td>
    <td><img src="docs/screenshots/settings-tasks.png" alt="Диспетчер задач"><br><sub>Диспетчер задач</sub></td>
  </tr>
</table>

## Возможности

- **Бар и рамка**: тонкая рамка вокруг экрана с баром; панели выезжают из её кромок.
- **Дашборд** под часами: музыка с синхронизированным текстом, погода, календарь, задачи и
  помидоро, системный монитор и быстрые настройки.
- **Лаунчер** у нижней кромки: приложения, окна, ссылки, калькулятор и команды. Слово,
  набранное не в той раскладке, всё равно находит приложение.
- **Окно настроек**: Wi‑Fi, Bluetooth, звук, экран, клавиатура, мышь, питание, обои и цвета,
  а также диспетчер задач.
- **Уведомления**, OSD громкости и яркости, меню питания, шпаргалка по биндам.
- **Экран блокировки** и **экран входа** для greetd: 11 тем и видео на фоне.
- **Цвета из обоев** через wallust, плавно перетекают при каждой смене.
- Русский и английский, переключаются на лету.

## Установка

Для Arch Linux, CachyOS и других систем на основе Arch:

```sh
bash <(curl -fsSL https://raw.githubusercontent.com/Sam1624/kasumi/main/install.sh)
```

Отметьте нужное и нажмите Enter. Скрипт сам узнает, что уже установлено и откуда брать остальное,
покажет полный план и ничего не изменит, пока вы не согласитесь. Меню открывается на английском,
клавиша `l` переключает его на русский.

| Компонент | | Что ставится | Откуда |
| --- | --- | --- | --- |
| kasumi | **обязательно** | `quickshell` `hyprland` `networkmanager` `upower` `pipewire` `wireplumber` `pipewire-pulse` `pipewire-jack` `ttf-jetbrains-mono-nerd` `python` `curl` `git` | репозитории |
| Запуск вместе с Hyprland | рекомендуется | несколько строк в конфиге Hyprland | – |
| Цвета из обоев | рекомендуется | [`wallust`](https://codeberg.org/explosion-mental/wallust) и шаблон для него | **AUR**, а если сборка не удалась, cargo |
| Выбор обоев | рекомендуется | `skwd-wall-v2-bin`, связка с wallust | **AUR** |
| Блокировка по простою и перед сном | рекомендуется | `swayidle` | репозитории |
| Спектр музыки | рекомендуется | `cava` | репозитории |
| Скриншоты и пипетка | рекомендуется | `grim` `slurp` `wl-clipboard` `hyprpicker` `libnotify` | репозитории |
| Яркость экрана | рекомендуется | `brightnessctl` | репозитории |
| Bluetooth | рекомендуется | `bluez` `bluez-utils` | репозитории |
| Ночной свет | рекомендуется | `hyprsunset` | репозитории |
| Поиск обоев по описанию | по желанию | `skwd-lens-bin` (скачивает модель на 430 МБ) | **AUR** |
| [Экран входа](#экран-входа) | по желанию | `greetd` `greetd-agreety` `qt6-multimedia-ffmpeg` `ffmpeg` | репозитории |
| Батарея мыши ATK / VXE | по желанию | правило udev | – |
| Dotfiles: вся настройка рабочего стола | по желанию | [dotfiles](https://github.com/Sam1624/dotfiles) и программы, которые они настраивают | репозитории, `clipse` из **AUR** |

Рекомендуемое отмечено сразу, остальное нет. Без рекомендуемых компонентов kasumi работает,
просто не будет соответствующей функции. Если помощника для AUR нет, скрипт поставит `yay`.

- Скрипт можно запустить ещё раз, чтобы добавить компонент: готовое он пропустит.
- Файлы, которые он меняет, копируются рядом как `*.bak-<дата>`. Чужой `~/.config/quickshell`
  так же отодвигается в сторону.
- Экран входа не заменит ваш дисплейный менеджер, пока вы отдельно это не подтвердите.
- `install.sh --dry-run` только показывает, что будет сделано, `--yes` ни о чём не спрашивает,
  `--lang ru` включает русский.

> [!NOTE]
> Hyprland должен быть настроен на Lua (`hyprland.lua`): с версии 0.57 он больше не читает
> `hyprland.conf`. Если у вас только старый файл, скрипт его не тронет и создаст `hyprland.lua`
> из примера Hyprland, а свои настройки туда нужно будет перенести.

<details>
<summary><b>Установка вручную</b></summary>

1. Пакеты из таблицы выше. В Arch `quickshell` лежит в `extra`, поэтому для обязательной части
   помощник AUR не нужен:

   ```sh
   sudo pacman -Syu --needed quickshell hyprland networkmanager upower pipewire wireplumber \
       pipewire-pulse pipewire-jack ttf-jetbrains-mono-nerd python curl git
   yay -S wallust        # по желанию: цвета из обоев
   ```

2. Сам конфиг:

   ```sh
   # сохранить старый конфиг, если он есть
   [ -d ~/.config/quickshell ] && mv ~/.config/quickshell ~/.config/quickshell.bak

   git clone https://github.com/Sam1624/kasumi ~/.config/quickshell
   qs        # пробный запуск из терминала
   ```

3. Автозапуск в `hyprland.lua`:

   ```lua
   hl.on("hyprland.start", function()
   	hl.exec_cmd("uwsm app -- quickshell")   -- или просто "qs", если без uwsm
   	-- блокировка по простою и перед сном через встроенный экран блокировки
   	hl.exec_cmd([[uwsm app -- swayidle -w timeout 300 '~/.config/quickshell/scripts/lock.sh' before-sleep '~/.config/quickshell/scripts/lock.sh']])
   end)
   ```

4. Цвета: wallust 3.x должен записывать `~/.cache/wallust/colors.json`, плоский JSON с полями
   `background`, `foreground`, `cursor` и `color0`…`color15`. Пока файла нет, используются цвета
   по умолчанию.

5. Батарея беспроводной мыши ATK / VXE требует доступа к hidraw:

   ```sh
   sudo cp ~/.config/quickshell/scripts/udev/70-atk-mouse.rules /etc/udev/rules.d/
   sudo udevadm control --reload && sudo udevadm trigger --subsystem-match=hidraw
   ```

`hyprlock` нужен, только если выключен встроенный экран блокировки.

</details>

## Обновление

`main` меняется только с выходом нового
[релиза](https://github.com/Sam1624/kasumi/releases), там же описано, что изменилось:

```sh
git -C ~/.config/quickshell pull
qs ipc call shell restart
~/.config/quickshell/scripts/greeter.sh install   # только если пользуетесь экраном входа
```

## Лаунчер

`Super + D` выдвигает лаунчер из нижней кромки: слева ваши обои, справа поиск и результаты.
Частые приложения идут первыми, а слово, набранное не в той раскладке, всё равно находит
приложение (`ашкуащч` → Firefox).

| Что ввести | Что будет |
| --- | --- |
| название | приложения, открытые окна и ссылки; буквы можно пропускать (`ffx` → Firefox) |
| `2+2*2`, `=sqrt(2)` | калькулятор, `Enter` копирует результат |
| `>htop` | выполнит команду, `Shift + Enter` — в терминале |
| что угодно другое | последняя строка ищет в интернете |

`↑`/`↓` — выбор, `Enter` — открыть, `Tab` — вкладки «Приложения», «Окна», «Ссылки», `Esc`
очищает поиск, второй раз закрывает. Пока лаунчер открыт, громкость и яркость показываются
прямо в строке поиска. Бинды Hyprland:

```lua
hl.bind("SUPER + D", hl.dsp.exec_cmd("qs ipc call launcher toggle"))
hl.bind("SUPER + I", hl.dsp.exec_cmd("qs ipc call launcher links"))
hl.bind("SUPER + P", hl.dsp.exec_cmd("qs ipc call power toggle"))   -- меню питания, стрелки и Enter
```

## Окно настроек

`Super + Shift + I` (или шестерёнка в шапке дашборда, или «настройки» в лаунчере)
открывает обычное окно, где собраны все настройки. Изменения применяются сразу и
сохраняются: настройки kasumi — в `config/user.json`, параметры Hyprland — в
`~/.config/hypr/kasumi-settings.lua` (см. [Hyprland](#hyprland)).

| Раздел | Что там |
| --- | --- |
| Обои и цвета | галерея обоев, палитра wallust, параметры `wallust.toml` |
| Интерфейс, Лаунчер, Блокировка и файлы | профиль и аватар, панели, OSD, ссылки, терминал, скриншоты |
| Окна | отступы, рамки, скругление, размытие, тени, прозрачность, анимации |
| Wi‑Fi, Bluetooth, Звук | сети, устройства, выходы и входы, громкость приложений |
| Экран | яркость, ночной свет, разрешение, частота и масштаб (с откатом через 15 с) |
| Питание и батарея | износ батареи, профили питания, Caffeine |
| Клавиатура, Мышь и тачпад | раскладки и их переключение, повтор, скорость указателя, тап и прокрутка |
| Уведомления, Дата, время и язык | тосты, часовой пояс, 24-часовой формат, язык интерфейса |
| Диспетчер задач | процессы (сортировка, поиск, завершение), графики CPU, памяти, сети и диска |

`Ctrl + F` — поиск по всем настройкам, `Ctrl + Tab` / `Ctrl + Shift + Tab` — соседний раздел,
`Ctrl + W` — закрыть. `Ctrl + Shift + Esc` сразу открывает диспетчер задач.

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

## Настройка

Всё, что предполагается менять, собрано в [`config/Config.qml`](config/Config.qml);
большую часть можно поменять в [окне настроек](#окно-настроек).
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
| `launcherLinks`, `searchUrl` | вкладка ссылок в лаунчере и поиск в интернете |
| `terminal` | терминал для команд `>` по `Shift + Enter` |

Цвета и размеры — в [`theme/Theme.qml`](theme/Theme.qml).

## Экран входа

У kasumi есть свой экран входа, поэтому он может заменить SDDM, GDM и другие дисплейные менеджеры:

- фоном может быть **видео, гифка или картинка** либо живая сцена, которую рисует тема;
- **11 тем** с разными палитрами, раскладками и часами;
- тема, фон и язык переключаются **прямо на экране входа**, и оболочка запускается на выбранном языке.

![Экран входа](docs/screenshots/greeter.jpg)

<table>
  <tr>
    <td><img src="docs/screenshots/greeter-tokyo-night.jpg" alt="Tokyo Night"><br><sub>Tokyo Night</sub></td>
    <td><img src="docs/screenshots/greeter-catppuccin.jpg" alt="Catppuccin Mocha"><br><sub>Catppuccin Mocha</sub></td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/greeter-sakura.jpg" alt="Sakura"><br><sub>Sakura</sub></td>
    <td><img src="docs/screenshots/greeter-kanagawa.jpg" alt="Kanagawa"><br><sub>Kanagawa</sub></td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/greeter-gruvbox.jpg" alt="Gruvbox"><br><sub>Gruvbox</sub></td>
    <td><img src="docs/screenshots/greeter-dracula.jpg" alt="Dracula"><br><sub>Dracula</sub></td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/greeter-nord.jpg" alt="Nord"><br><sub>Nord</sub></td>
    <td><img src="docs/screenshots/greeter-rose-pine.jpg" alt="Rosé Pine"><br><sub>Rosé Pine</sub></td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/greeter-everforest.jpg" alt="Everforest"><br><sub>Everforest</sub></td>
    <td><img src="docs/screenshots/greeter-themes.jpg" alt="Выбор темы"><br><sub>Выбор темы</sub></td>
  </tr>
</table>

![Выбор фона](docs/screenshots/greeter-backgrounds.jpg)

Обои на скриншотах показаны для примера, в репозиторий они не входят.

Это экран входа (greeter) для [greetd](https://sr.ht/~kennylevinsen/greetd/): greetd проверяет
пароль через PAM и запускает сессию, а Quickshell только рисует экран внутри отдельного
минимального Hyprland. X11 не нужен.

> [!WARNING]
> Это новая функция, и она заменяет программу, которая пускает вас в систему. Не удаляйте текущий
> дисплейный менеджер и сначала прочитайте раздел [Если что-то пошло не так](#если-что-то-пошло-не-так).

### Попробовать

Открывается в окне и ничего не меняет в системе. Пароль — `demo`, `Esc` закрывает:

```sh
cd ~/.config/quickshell
scripts/greeter.sh preview                      # фон-градиент
scripts/greeter.sh preview ~/Videos/night.mp4   # со своим файлом
```

### Установка

Скрипт запускается от обычного пользователя, `sudo` он спросит сам. Если вы отметили
экран входа в [установщике](#установка), шаги 1–3 он уже сделал.

1. Пакеты (Arch). `qt6-multimedia-ffmpeg` нужен только для видео:

   ```sh
   sudo pacman -S greetd greetd-agreety qt6-multimedia-ffmpeg
   ```

2. Скопировать экран входа в систему. Дисплейный менеджер пока остаётся прежним:

   ```sh
   scripts/greeter.sh install
   scripts/greeter.sh background ~/Videos/night.mp4
   ```

3. По желанию: открывать KWallet или GNOME Keyring паролем от входа. Меняет `/etc/pam.d/greetd`:

   ```sh
   scripts/greeter.sh keyring
   ```

4. Проверить с настоящим greetd на tty8, рядом с текущим дисплейным менеджером. Из запущенной
   сессии проверяется только пароль, новая сессия не запускается. Чтобы пройти вход до конца,
   сначала выйдите из сессии и запустите команду из TTY (`Ctrl + Alt + F3`):

   ```sh
   scripts/greeter.sh test
   sudo systemctl stop kasumi-greeter-test      # когда закончите
   ```

   Если вы вошли через эту проверку, её остановка закроет вашу сессию: сначала сохраните работу или просто перезагрузитесь.

5. Всё работает? Переключиться и перезагрузиться:

   ```sh
   scripts/greeter.sh enable
   ```

### Если что-то пошло не так

- Если графика дважды не запустилась, вместо неё появится обычный текстовый вход.
- Если экран остаётся чёрным, нажмите `Ctrl + Alt + F3`, войдите и верните прежний дисплейный менеджер:

  ```sh
  ~/.config/quickshell/scripts/greeter.sh disable
  sudo reboot
  ```

- Логи: `journalctl -b -t kasumi-greeter` (экран входа), `journalctl -b -u greetd` (greetd),
  `journalctl -b -t kasumi-session` (запуск сессии).

### Фон, тема и язык

Всё это меняется кнопками вверху экрана входа, выбор запоминается.

**Фоны.** Под кнопкой «Фон» видно всё, что лежит в `/var/lib/kasumi-greeter/backgrounds`. Папка
принадлежит вам, поэтому файлы можно просто положить туда или добавить скриптом (без `sudo`):

```sh
scripts/greeter.sh background ~/Videos/*.mp4      # добавить несколько, включить первый
scripts/greeter.sh background night.mp4           # включить уже добавленный
scripts/greeter.sh background none                # живая сцена темы
scripts/greeter.sh background                     # список
```

Подходят mp4, webm, mkv, mov, m4v, avi, gif, png, jpg, webp. Лучше всего короткие зацикленные ролики
в 1080p, звук никогда не воспроизводится. Файлы должны быть доступны на чтение всем (`chmod 644`),
скрипт делает это сам. Для миниатюр видео нужен `ffmpeg`.

**Темы.** «По обоям» повторяет цвета оболочки, у остальных своя палитра: Catppuccin Mocha, Dracula,
Everforest, Gruvbox, Kanagawa, Kasumi, Nord, Rosé Pine, Sakura, Tokyo Night.

```sh
scripts/greeter.sh theme sakura                   # включить, без имени — список
```

Тема — это небольшой JSON-файл, как сделать свою: [greeter/themes/README.md](greeter/themes/README.md).

**Язык.** Язык, выбранный на экране входа, становится языком оболочки после входа. Если потом
сменить его в дашборде, экран входа тоже переключится.

### Настройка экрана входа

| Файл | Что внутри |
| --- | --- |
| `/var/lib/kasumi-greeter/config.json` | настройки из таблицы ниже; файл ваш, `sudo` не нужен |
| `/etc/kasumi-greeter/local.lua` | раскладки и мониторы в Lua-синтаксисе Hyprland; при первой установке берутся из вашей сессии |

| Ключ | По умолчанию | Что это |
| --- | --- | --- |
| `theme`, `background`, `language` | `auto`, сцена, из оболочки | см. выше |
| `dim` | `0.35` | затемнение видео или картинки, 0–1 |
| `blur` | `0` | размытие фона, 0–1 |
| `videoSpeed` | `1` | скорость видео |
| `defaultUser` | вы | выбран при первом запуске, потом запоминается последний |
| `defaultSession` | `"hyprland-uwsm"` | имя файла из `/usr/share/wayland-sessions` без `.desktop` |

Цвета обоев, аватар и язык копируются из оболочки сами, пока она запущена.

| Команда | Что делает |
| --- | --- |
| `greeter.sh install` | она же обновляет: запускайте после каждого `git pull` |
| `greeter.sh sync` | скопировать цвета, аватар и язык прямо сейчас |
| `greeter.sh status` | что установлено и какой дисплейный менеджер включён |
| `greeter.sh disable` | вернуть прежний дисплейный менеджер |
| `greeter.sh uninstall` | удалить всё, включая фоны |

Клавиши: `Enter` — войти, `Esc` — очистить, `Tab` — следующая сессия, `↑`/`↓` — пользователь.
В списке только сессии Wayland.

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

Окну настроек нужны своё правило и клавиши:

```lua
hl.window_rule({
	name = "kasumi-settings",
	match = { class = "org.quickshell", title = "^kasumi$" },
	float = true,
	center = true,
	size = { 1120, 740 },
})
hl.bind("SUPER + SHIFT + I", hl.dsp.exec_cmd("qs ipc call settings toggle"))
hl.bind("CTRL + SHIFT + Escape", hl.dsp.exec_cmd("qs ipc call settings open tasks"))
```

Параметры Hyprland, изменённые там (Окна, Клавиатура, Мышь, Экран), применяются через
`hyprctl eval` и записываются в `~/.config/hypr/kasumi-settings.lua`. Подключите его в
самом конце `hyprland.lua`, чтобы они переживали перезагрузку (установщик добавляет эту строку):

```lua
pcall(dofile, os.getenv("HOME") .. "/.config/hypr/kasumi-settings.lua")
```

Кнопка сброса у такого параметра убирает его из файла и перезагружает Hyprland.
Для этих параметров нужен Lua-конфиг (`hyprland.lua`).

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

## Языки

Интерфейс переведён на русский и английский. Язык выбирается в окне настроек
(«Дата, время и язык») или во вкладке «Настройки» дашборда; по умолчанию берётся из
`Config.language`, а если там пусто — из системной локали. Строки лежат в
`i18n/<код>.json`, правки применяются на лету. Как добавить язык или новую строку — в
[i18n/README.md](i18n/README.md); `scripts/i18n-check.py` показывает недостающие и
непереведённые ключи.

## Разработка

- `scripts/lint.sh [файлы]` — qmllint с модулями `qs.*`.
- `scripts/install-hooks.sh` — git-хуки: pre-commit линтит изменённые файлы и
  проверяет, что все ключи переводов есть в `i18n/en.json`, pre-push не пускает
  в этот репозиторий ничего, кроме релизов.
- `scripts/release.sh X.Y.Z [--dry-run]` — опубликовать `dev` одним коммитом в
  `main` с тегом и релизом на GitHub.
- `scripts/i18n-check.py [--fix]` — сверка переводов с кодом.
- `scripts/format.sh [файлы]` — qmlformat.
- Горячая перезагрузка Quickshell не подхватывает новые сервисы и новые
  встроенные `component X:` в уже загруженных файлах — после таких правок
  нужен перезапуск: `qs ipc call shell restart`.

### Структура

```
shell.qml        точка входа: какие окна создаются
greeter.qml      то же для экрана входа
greeter/         его системная часть: запуск, конфиги Hyprland и greetd
config/          Config — пользовательские настройки (город, аватар, команды…)
i18n/            переводы интерфейса: en.json (эталон), ru.json
theme/           Theme — дизайн-токены; WallustColors — палитра
state/           PopupState — какие панели открыты (hover + закрепление);
                 LauncherState, LockState, BarTooltip, DevState
services/        синглтоны с данными, без UI:
                 Audio, Backlight, BatteryInfo, BluetoothInfo, Wifi,
                 SystemStats, Weather, Time, HostInfo, KeyboardLayout, LockKeys,
                 Notifications, Session, NightLight, Caffeine, AgentActivity,
                 Media, Lyrics, Cava, Processes, Todo, Pomodoro,
                 ColorPicker, Keybinds, Wallpaper, MouseBattery, Persist, I18n,
                 LoginScreen, Launcher, HyprSettings, Wallust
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
  launcher/      лаунчер приложений у нижней кромки
  osd/           OSD громкости, яркости, Caps/Num Lock и раскладки
  lock/          экран блокировки (ext-session-lock + PAM)
  greeter/       экран входа для greetd
  settings/      окно настроек, его элементы и страницы (pages/)
  cheatsheet/    шпаргалка по биндам Hyprland
  dev/           IPC для разработки
install.sh       установщик, см. «Установка»
scripts/         lock.sh, greeter.sh, lint.sh, format.sh, i18n-check.py, хуки git
```

Импорты идут через модуль `qs` (корень конфига): `import qs.services`,
`import qs.components` и т. д. Виджеты не опрашивают систему сами — они
только отображают свойства сервисов. Сервисы, которые что-то опрашивают,
работают, только пока их кто-то показывает (`Watch { target: Cava; when: … }`).

## Благодарности

- [Quickshell](https://quickshell.org) — сам фреймворк
- [wallust](https://codeberg.org/explosion-mental/wallust) — цвета из обоев
- [wttr.in](https://wttr.in) — погода, [LRCLIB](https://lrclib.net) — синхронизированные тексты
- [cava](https://github.com/karlstav/cava) — спектр
- Протокол батареи мыши подсмотрен в Wireless-Device-Battery-Monitor

## Лицензия

[MIT](LICENSE)
