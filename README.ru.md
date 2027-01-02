<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/logo/kasumi-logo-dark.svg">
  <img src="docs/logo/kasumi-logo-light.svg" alt="kasumi" width="360">
</picture>

**Оболочка рабочего стола для Hyprland на Quickshell.**<br>
*kasumi* по-японски «дымка»: матовая рамка вокруг экрана, которая берёт цвета из обоев.

[![Release](https://img.shields.io/github/v/release/Sam1624/kasumi?color=a78bfa&label=release)](https://github.com/Sam1624/kasumi/releases)
[![License: MIT](https://img.shields.io/badge/license-MIT-6ee7d8.svg)](LICENSE)
[![Quickshell](https://img.shields.io/badge/Quickshell-QML-41cd52)](https://quickshell.org)
[![Hyprland](https://img.shields.io/badge/Hyprland-0.57%2B-58e1ff)](https://hyprland.org)

**[Сайт](https://sam1624.github.io/kasumi/)** · **[Установщик](https://github.com/Sam1624/kasumi-installer)** · [Релизы](https://github.com/Sam1624/kasumi/releases) · [Dotfiles](https://github.com/Sam1624/dotfiles) · [English](README.md) | **Русский**

</div>

<a href="https://sam1624.github.io/kasumi/#tour"><img src="docs/media/tour-poster.jpg" alt="Двухминутный обзор kasumi"></a>

<p align="center"><sub>Две минуты, один дубль на настоящем ноутбуке, без звука. Данные на экране выдуманы: для скриншотов у kasumi есть демо-режим.</sub></p>

## Цвета следуют за обоями

Выберите обои, и вся оболочка перетечёт в их палитру: рамка, панели, виджеты и экран входа.
Палитру составляет [wallust](https://codeberg.org/explosion-mental/wallust), а kasumi плавно
переходит к ней.

<table>
  <tr>
    <td width="33%"><img src="docs/screenshots/desktop.webp" alt="kasumi в бирюзовой палитре"></td>
    <td width="33%"><img src="docs/screenshots/desktop-purple.webp" alt="kasumi в фиолетовой палитре"></td>
    <td width="33%"><img src="docs/screenshots/desktop-pink.webp" alt="kasumi в розовой палитре"></td>
  </tr>
</table>

<p align="center"><img src="docs/media/colours.gif" alt="Новые обои перекрашивают оболочку" width="720"></p>

## Что внутри

<table>
  <tr>
    <td valign="top" width="50%"><img src="docs/screenshots/dashboard-0.webp" alt="Обзор дашборда"><br><sub><b>Дашборд</b>: музыка, погода, календарь и задачи под часами</sub></td>
    <td valign="top" width="50%"><img src="docs/screenshots/dashboard-1.webp" alt="Вкладка медиа"><br><sub><b>Медиа</b>: плеер, синхронизированный текст и микшер</sub></td>
  </tr>
  <tr>
    <td valign="top"><img src="docs/screenshots/dashboard-2.webp" alt="Вкладка системы"><br><sub><b>Система</b>: нагрузка, сеть, диски и процессы</sub></td>
    <td valign="top"><img src="docs/screenshots/dashboard-3.webp" alt="Вкладка задач"><br><sub><b>Задачи</b> со сроками и таймер помидоро</sub></td>
  </tr>
  <tr>
    <td valign="top"><img src="docs/screenshots/dashboard-4.webp" alt="Быстрые настройки"><br><sub><b>Быстрые настройки</b>: Wi‑Fi, Bluetooth, ползунки, режим питания</sub></td>
    <td valign="top"><img src="docs/screenshots/notifications.webp" alt="Центр уведомлений"><br><sub><b>Центр уведомлений</b>, сгруппированный по приложениям</sub></td>
  </tr>
  <tr>
    <td valign="top"><img src="docs/screenshots/launcher-calc.webp" alt="Лаунчер с калькулятором"><br><sub><b>Лаунчер</b>: приложения, окна, ссылки, калькулятор и команды</sub></td>
    <td valign="top"><img src="docs/screenshots/launcher-links.webp" alt="Ссылки в лаунчере"><br><sub>Свои <b>ссылки</b> на расстоянии одной клавиши</sub></td>
  </tr>
  <tr>
    <td valign="top"><img src="docs/screenshots/settings-widgets.webp" alt="Настройки виджетов"><br><sub><b>Виджеты рабочего стола</b>: 21 штука, у каждого свои параметры</sub></td>
    <td valign="top"><img src="docs/screenshots/settings-glass.webp" alt="Настройки стекла"><br><sub><b>Стекло</b>: насколько всё матовое и тонированное</sub></td>
  </tr>
  <tr>
    <td valign="top"><img src="docs/screenshots/settings-appearance.webp" alt="Обои и цвета"><br><sub><b>Окно настроек</b>: галерея обоев и палитра</sub></td>
    <td valign="top"><img src="docs/screenshots/settings-display.webp" alt="Настройки экрана"><br><sub>Экран, звук, Wi‑Fi, Bluetooth, клавиатура и ещё 14 страниц</sub></td>
  </tr>
  <tr>
    <td valign="top"><img src="docs/screenshots/lockscreen.webp" alt="Экран блокировки"><br><sub><b>Экран блокировки</b> с плеером и погодой</sub></td>
    <td valign="top"><img src="docs/screenshots/cheatsheet.webp" alt="Шпаргалка по биндам"><br><sub><b>Шпаргалка по биндам</b> из вашего конфига Hyprland</sub></td>
  </tr>
</table>

<sub>Скриншоты сняты с английским интерфейсом; по-русски kasumi выглядит так же.</sub>

Больше скриншотов, видеообзор и короткие ролики про каждую часть — на
**[сайте](https://sam1624.github.io/kasumi/)**.

## Возможности

- **Бар и рамка**: тонкая рамка вокруг экрана с баром; панели выезжают из её кромок.
- **Дашборд** под часами: музыка с синхронизированным текстом, погода, календарь, задачи и
  помидоро, системный монитор и быстрые настройки.
- **Виджеты рабочего стола**: часы, плеер, текст песни, спектр музыки, задачи, погода, заметка,
  фоторамка, солнце и луна и другие. Перетащите, чтобы подвинуть, потяните за угол, чтобы
  изменить размер; у каждого виджета свои параметры, у каждого монитора своя раскладка.
- **Лаунчер** у нижней кромки: приложения, окна, ссылки, калькулятор и команды. Слово,
  набранное не в той раскладке, всё равно находит приложение.
- **Окно настроек** на 19 страниц: от Wi‑Fi и мониторов до раскладок клавиатуры и диспетчера задач.
- **Стекло**: матовые тонированные панели и виджеты поверх размытых обоев, настраиваются в окне настроек.
- **Уведомления**, OSD громкости и яркости, меню питания, шпаргалка по биндам.
- **Экран блокировки** и **экран входа** для greetd: 11 тем и видео на фоне.
- **Цвета из обоев** через wallust, плавно перетекают при каждой смене.
- Русский и английский, переключаются на лету.

## Установка

kasumi ставится **[kasumi-installer](https://github.com/Sam1624/kasumi-installer)** — одной
программой, которая устанавливает его, обновляет и убирает обратно:

```sh
curl -fsSL https://raw.githubusercontent.com/Sam1624/kasumi-installer/main/get.sh | sh
```

Скрипт скачивает свежий релиз установщика, сверяет контрольную сумму, кладёт его в
`~/.local/bin/kasumi` и запускает `kasumi install` ([сначала прочитать скрипт](https://github.com/Sam1624/kasumi-installer/blob/main/get.sh)).
С Go 1.26 или новее можно собрать его самому:
`go install github.com/Sam1624/kasumi-installer/cmd/kasumi@latest && "$(go env GOPATH)/bin/kasumi" install`.
Совсем без установщика: [Установка вручную](https://github.com/Sam1624/kasumi/wiki/Установка-вручную).

<p align="center"><img src="docs/screenshots/installer.webp" alt="Установщик: выбор компонентов" width="860"></p>

- **Вы выбираете, что ставить.** У каждого компонента написано, зачем он; рекомендуемые уже
  отмечены, а то, что стоит, помечено и пропускается. Первый экран спрашивает язык.
- **Каждое изменение видно заранее.** Пока ничего не сделано, экран обзора показывает все
  пакеты, команды и файлы, с diff для каждого правимого файла. `--dry-run` печатает тот же
  план и ничего не меняет.
- **Всё можно отменить.** Каждый запуск сохраняет заменённое в снимок: `kasumi restore`
  откатывает последний запуск, `kasumi restore --all` возвращает систему к виду до kasumi.

### Системные требования

| | Arch Linux и производные | Ubuntu (экспериментально) |
| --- | --- | --- |
| Система | Arch Linux, CachyOS, EndeavourOS и другие системы на базе Arch | **Ubuntu 26.04** или новее |
| Процессор | x86_64 | x86_64 |
| Hyprland | 0.57 или новее, конфиг на Lua (установщик его настроит) | 0.57 или новее из PPA (установщик его добавит) |
| Графика | видеокарта с драйвером Vulkan — для выбора обоев | то же: `mesa-vulkan-drivers` для AMD и Intel |
| Память | 4 ГБ; 8 ГБ, если wallust придётся собирать через cargo | рекомендуется 8 ГБ: wallust всегда собирается через cargo |
| Диск | около 2 ГБ под пакеты | около 3 ГБ: ставится ещё и Rust |
| Ещё | пользователь с `sudo` (не root), systemd, интернет во время установки | то же |

kasumi рассчитан на экраны ноутбуков и мониторов от 1366×768. Сам установщик работает в
любом терминале, лучше всего — в терминале с true color.

> [!IMPORTANT]
> **Поддержка Ubuntu экспериментальная, и поставить её может любой.** В Ubuntu слишком старый
> Hyprland и нет Quickshell, поэтому установщик берёт их из PPA сообщества
> ([cppiber/hyprland](https://launchpad.net/~cppiber/+archive/ubuntu/hyprland),
> [duxlabs/dux-repo](https://launchpad.net/~duxlabs/+archive/ubuntu/dux-repo)), выбор обоев — из
> его релизов на GitHub, шрифт — из Nerd Fonts, а wallust собирает через cargo. Работает она на
> ветке `ubuntu` kasumi, где лежат нужные Ubuntu исправления. Весь цикл (установка, экран входа,
> смена обоев, `restore --all`) проверен на чистой Ubuntu 26.04, но проверено не всё: если
> что-то пошло не так, пожалуйста, [создайте issue](https://github.com/Sam1624/kasumi-installer/issues).
> Dotfiles автора там тоже работают, файловым менеджером в них будет Nautilus.

> [!NOTE]
> Hyprland должен быть настроен на Lua (`hyprland.lua`): с версии 0.57 он больше не читает
> `hyprland.conf`. Если у вас только старый файл, установщик его не трогает и создаёт
> `hyprland.lua` из примера Hyprland, так что свои настройки придётся перенести.

### Обновление

```sh
kasumi update
```

Обновляет kasumi, сам установщик и dotfiles автора (если они стоят) с GitHub; `--check`
только проверяет. Ветка `main` kasumi двигается только с новым
[релизом](https://github.com/Sam1624/kasumi/releases), а в его заметках написано, что изменилось.
Оболочка и dotfiles обновляются, только если это не заденет ваши изменения.

### Удаление

```sh
kasumi uninstall
```

Показывает, что будет отменено, и сначала спрашивает. На экране два пути: снять kasumi и
оставить остальное (пакеты, dotfiles) или вернуть всю систему к виду до kasumi: ваши прежние
конфиги, службы, прежний экран входа и, если скажете, пакеты, которые ставил kasumi. Ничего
вашего не удаляется. `kasumi restore --all` делает второе без экрана.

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
> дисплейный менеджер и сначала прочитайте раздел [Если что-то пошло не так](https://github.com/Sam1624/kasumi/wiki/Экран-входа#если-что-то-пошло-не-так).

Установщик настроит его, если отметить его там. Как сначала попробовать его в окне, поставить
вручную, добавить фоны и выбрать тему — на странице **[Экран входа](https://github.com/Sam1624/kasumi/wiki/Экран-входа)** в вики.

## Документация

Остальное — в **[вики](https://github.com/Sam1624/kasumi/wiki/Главная)**:

| | |
| --- | --- |
| [Лаунчер](https://github.com/Sam1624/kasumi/wiki/Лаунчер) · [Окно настроек](https://github.com/Sam1624/kasumi/wiki/Окно-настроек) · [Управление](https://github.com/Sam1624/kasumi/wiki/Управление) | как пользоваться каждый день |
| [Настройка](https://github.com/Sam1624/kasumi/wiki/Настройка) · [Настройка Hyprland](https://github.com/Sam1624/kasumi/wiki/Настройка-Hyprland) · [Команды IPC](https://github.com/Sam1624/kasumi/wiki/Команды-IPC) | свои настройки, правила и бинды |
| [Экран входа](https://github.com/Sam1624/kasumi/wiki/Экран-входа) · [Языки](https://github.com/Sam1624/kasumi/wiki/Языки) · [Установка вручную](https://github.com/Sam1624/kasumi/wiki/Установка-вручную) | если настраивать самому |
| [Вопросы](https://github.com/Sam1624/kasumi/wiki/Вопросы) · [Разработка](https://github.com/Sam1624/kasumi/wiki/Разработка) | ответы и как устроен код |

## Благодарности

- [Quickshell](https://quickshell.org) — сам фреймворк
- [wallust](https://codeberg.org/explosion-mental/wallust) — цвета из обоев
- [wttr.in](https://wttr.in) — погода, [LRCLIB](https://lrclib.net) — синхронизированные тексты
- [cava](https://github.com/karlstav/cava) — спектр
- Протокол батареи мыши подсмотрен в Wireless-Device-Battery-Monitor

## Лицензия

[MIT](LICENSE)
