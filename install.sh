#!/usr/bin/env bash
# kasumi installer for Arch Linux, CachyOS and other Arch-based systems.
#
#   bash <(curl -fsSL https://raw.githubusercontent.com/Sam1624/kasumi/main/install.sh)
#
# Shows a list of components, installs the chosen ones and sets them up. Safe to
# run again: what is already there is skipped, files it changes are backed up.
#
#   --dry-run       show what would be done, change nothing
#   --yes           no questions: the required and recommended components
#   --with A,B      also select components     --without A,B   leave them out
#   --lang ru       in Russian; the l key in the list switches it too
#   --list          names of the components
set -u

# Count characters, not bytes, even if the system locale has not been generated
probe=я
[ ${#probe} -eq 1 ] || LC_ALL=C.UTF-8

repo=${KASUMI_REPO:-https://github.com/Sam1624/kasumi}
dotfiles_repo=${KASUMI_DOTFILES_REPO:-https://github.com/Sam1624/dotfiles}
config=${XDG_CONFIG_HOME:-$HOME/.config}
dest=$config/quickshell
dotfiles=$config/dotfiles
stamp=$(date +%Y%m%d-%H%M%S)
# wallust from an earlier run may have been built with cargo
[ -d "$HOME/.cargo/bin" ] && PATH=$PATH:$HOME/.cargo/bin

dry=0
yes=0
ui=en
with=
without=

# ── Components ──
# kind: required | recommended | optional
ids=(core autostart wallust skwd lock media screenshot brightness bluetooth nightlight lens greeter mouse dotfiles)
declare -A kind=(
    [core]=required [autostart]=recommended [wallust]=recommended [skwd]=recommended
    [lock]=recommended [media]=recommended [screenshot]=recommended [brightness]=recommended
    [bluetooth]=recommended [nightlight]=recommended
    [lens]=optional [greeter]=optional [mouse]=optional [dotfiles]=optional
)
# Where a package comes from (official repository or AUR) is found out on the
# spot: it differs between Arch and CachyOS and changes over time.
declare -A packages=(
    [core]="quickshell hyprland networkmanager upower pipewire wireplumber pipewire-pulse pipewire-jack ttf-jetbrains-mono-nerd python curl git"
    [autostart]=""
    [wallust]="wallust"
    [skwd]="skwd-wall-v2-bin"
    [lens]="skwd-lens-bin"
    [lock]="swayidle"
    [media]="cava"
    [screenshot]="grim slurp wl-clipboard hyprpicker libnotify"
    [brightness]="brightnessctl"
    [bluetooth]="bluez bluez-utils"
    [nightlight]="hyprsunset"
    [greeter]="greetd greetd-agreety qt6-multimedia-ffmpeg ffmpeg"
    [mouse]=""
    [dotfiles]="uwsm kitty neovim fastfetch cava awww yazi zsh fzf zoxide eza bat clipse flameshot playerctl brightnessctl wl-clipboard wtype swayidle nautilus fcitx5 polkit-kde-agent papirus-icon-theme"
)
# Name in the AUR if the package is missing from the repositories
declare -A aur_name=([quickshell]=quickshell-git)
declare -A chosen=()

# ── Texts ──
declare -A EN=(
    [title]="kasumi installer"
    [keys]="↑↓ move   space select   a all   r recommended only   l русский   enter continue   q quit"
    [required]="required" [recommended]="recommended" [optional]="optional"
    [here]="installed"
    [core]="kasumi and what it needs"
    [core.about]="Quickshell, Hyprland, network, sound and battery services, the font. Nothing works without it."
    [autostart]="Start with Hyprland"
    [autostart.about]="Adds one line to your Hyprland config, with a backup. Skipped if kasumi is already started there."
    [wallust]="Colours from the wallpaper (wallust)"
    [wallust.about]="The shell takes its colours from the wallpaper. Without it the default palette is used. Built from source, a few minutes."
    [skwd]="Wallpaper picker (skwd-wall)"
    [skwd.about]="Images and videos as wallpaper; runs wallust after every change."
    [lens]="Wallpaper search by description (skwd-lens)"
    [lens.about]="Finds wallpapers by words such as \"night city\". Downloads a 430 MB model, takes 570 MB."
    [lock]="Lock when idle and before sleep"
    [lock.about]="swayidle locks the screen after 5 minutes and before suspend. Without it you lock by hand."
    [media]="Music spectrum (cava)"
    [media.about]="Animated spectrum in the media pill of the bar."
    [screenshot]="Screenshots and colour picker"
    [screenshot.about]="Area screenshot and colour picker in the power menu, copying to the clipboard, notifications."
    [brightness]="Screen brightness"
    [brightness.about]="Brightness slider and OSD. Useful on laptops."
    [bluetooth]="Bluetooth"
    [bluetooth.about]="Bluetooth tile with the list of devices. Enables bluetooth.service."
    [nightlight]="Night light"
    [nightlight.about]="Warm colours in the evening, a tile in the settings."
    [greeter]="Login screen (instead of SDDM, GDM…)"
    [greeter.about]="Themes, video backgrounds, language switch. Only installed: you are asked separately before the display manager is changed."
    [mouse]="ATK / VXE mouse battery"
    [mouse.about]="Only for these wireless mice: a udev rule that lets the shell read the battery."
    [dotfiles]="Dotfiles: the whole desktop setup"
    [dotfiles.about]="Hyprland, kitty, Neovim and zsh configs of the author. REPLACES yours; the old ones are renamed to *.bak."
    [root]="Run it as your normal user, it asks for sudo itself."
    [arch]="This installer needs pacman: it works on Arch Linux, CachyOS, EndeavourOS and other Arch-based systems.
For anything else see \"Installation\" in the README: $repo"
    [notty]="No terminal to ask questions in. Use: bash <(curl …), or --yes."
    [unknown]="unknown component"
    [plan]="What will be done"
    [plan.repo]="From the repositories"
    [plan.aur]="From the AUR (built by users, not checked by Arch)"
    [plan.helper]="AUR helper (none found)"
    [plan.nothing]="All packages are already there."
    [plan.shell]="kasumi in"
    [plan.keep]="already there, left as it is"
    [plan.update]="already there, will be updated"
    [plan.clone]="will be downloaded"
    [plan.moved]="another config is there, it will be renamed to"
    [plan.nodb]="The package databases are empty, so the source of the packages will be found out after the update."
    [upgrade]="Update the whole system too? On Arch, installing without updating can break things."
    [go]="Start?"
    [cancelled]="Cancelled, nothing was changed."
    [s.packages]="Packages" [s.aur]="AUR" [s.shell]="kasumi" [s.setup]="Setup"
    [helper]="Installing the AUR helper yay"
    [cargo]="The AUR build of wallust failed, trying cargo"
    [need.failed]="A required package could not be installed, see the messages above. Nothing else was touched."
    [hypr.none]="There is no Hyprland config yet, starting from the example that comes with Hyprland."
    [hypr.old]="This Hyprland no longer reads hyprland.conf, so hyprland.lua is made from the example. The old file is untouched."
    [hypr.move]="Since 0.57 Hyprland reads only hyprland.lua. Move your keys and monitors there from"
    [hypr.has]="Hyprland already starts kasumi, its config was left alone."
    [backup]="backup"
    [network]="NetworkManager is not running, but another network service is. The Wi-Fi panel needs NetworkManager; switch when convenient: sudo systemctl enable --now NetworkManager"
    [greeter.enable]="Use the kasumi login screen from the next boot instead of the current display manager?"
    [greeter.later]="Login screen: try it with \"~/.config/quickshell/scripts/greeter.sh test\", then turn it on with \"~/.config/quickshell/scripts/greeter.sh enable\"."
    [start]="Start kasumi now?"
    [conflict]="These also show notifications or a bar and will get in the way, remove them from autostart:"
    [monitors]="dotfiles: check the monitors in ~/.config/hypr/modules/monitors.lua, they are set up for the author's laptop."
    [zsh]="dotfiles: to make zsh your shell run: chsh -s /usr/bin/zsh"
    [wall]="Pick a wallpaper to get your colours: skwd-wall-v2"
    [wall.manual]="To get colours from your wallpaper: wallust run /path/to/image"
    [relogin]="Log out and back in to Hyprland."
    [finished]="Done." [failed]="Finished, but these did not work:"
    [next]="Next"
    [again]="It is safe to run the installer again."
    [dry]="Dry run: nothing is changed."
)
declare -A RU=(
    [title]="Установка kasumi"
    [keys]="↑↓ выбор   пробел отметить   a всё   r рекомендуемое   l English   enter дальше   q выход"
    [required]="обязательно" [recommended]="рекомендуется" [optional]="по желанию"
    [here]="уже есть"
    [core]="kasumi и всё, что ей нужно"
    [core.about]="Quickshell, Hyprland, сеть, звук, батарея и шрифт. Без этого ничего не заработает."
    [autostart]="Запуск вместе с Hyprland"
    [autostart.about]="Добавит одну строку в конфиг Hyprland, с резервной копией. Если kasumi там уже запускается, пропустит."
    [wallust]="Цвета из обоев (wallust)"
    [wallust.about]="Оболочка берёт цвета из обоев. Без него будет палитра по умолчанию. Собирается из исходников несколько минут."
    [skwd]="Выбор обоев (skwd-wall)"
    [skwd.about]="Картинки и видео на рабочий стол; после каждой смены запускает wallust."
    [lens]="Поиск обоев по описанию (skwd-lens)"
    [lens.about]="Находит обои по словам вроде «ночной город». Скачивает модель на 430 МБ, занимает 570 МБ."
    [lock]="Блокировка по простою и перед сном"
    [lock.about]="swayidle блокирует экран через 5 минут и перед сном. Без него блокировать придётся вручную."
    [media]="Спектр музыки (cava)"
    [media.about]="Живой спектр в медиа-пилюле бара."
    [screenshot]="Скриншоты и пипетка"
    [screenshot.about]="Скриншот области и пипетка в меню питания, копирование в буфер, уведомления."
    [brightness]="Яркость экрана"
    [brightness.about]="Ползунок яркости и OSD. Нужно на ноутбуках."
    [bluetooth]="Bluetooth"
    [bluetooth.about]="Плитка Bluetooth со списком устройств. Включит bluetooth.service."
    [nightlight]="Ночной свет"
    [nightlight.about]="Тёплые цвета вечером, плитка в настройках."
    [greeter]="Экран входа (вместо SDDM, GDM…)"
    [greeter.about]="Темы, видео на фоне, смена языка. Только установит: перед сменой дисплейного менеджера спросит отдельно."
    [mouse]="Батарея мыши ATK / VXE"
    [mouse.about]="Только для этих беспроводных мышей: правило udev, чтобы оболочка видела заряд."
    [dotfiles]="Dotfiles: вся настройка рабочего стола"
    [dotfiles.about]="Конфиги Hyprland, kitty, Neovim и zsh автора. ЗАМЕНИТ ваши; старые будут переименованы в *.bak."
    [root]="Запускайте от обычного пользователя, sudo он спросит сам."
    [arch]="Установщику нужен pacman: он работает в Arch Linux, CachyOS, EndeavourOS и других системах на базе Arch.
Для остальных смотрите «Установка» в README: $repo"
    [notty]="Нет терминала, чтобы задать вопросы. Запустите так: bash <(curl …), или добавьте --yes."
    [unknown]="неизвестный компонент"
    [plan]="Что будет сделано"
    [plan.repo]="Из репозиториев"
    [plan.aur]="Из AUR (собирают пользователи, Arch их не проверяет)"
    [plan.helper]="Помощник для AUR (не найден)"
    [plan.nothing]="Все пакеты уже установлены."
    [plan.shell]="kasumi в"
    [plan.keep]="уже есть, останется как есть"
    [plan.update]="уже есть, будет обновлена"
    [plan.clone]="будет скачана"
    [plan.moved]="там другой конфиг, он будет переименован в"
    [plan.nodb]="Базы пакетов пусты, поэтому источник пакетов определится после обновления."
    [upgrade]="Обновить заодно всю систему? В Arch установка без обновления может что-нибудь сломать."
    [go]="Начинаем?"
    [cancelled]="Отменено, ничего не изменилось."
    [s.packages]="Пакеты" [s.aur]="AUR" [s.shell]="kasumi" [s.setup]="Настройка"
    [helper]="Ставлю помощник для AUR: yay"
    [cargo]="Собрать wallust из AUR не вышло, пробую через cargo"
    [need.failed]="Обязательный пакет не установился, причина выше. Больше ничего не тронуто."
    [hypr.none]="Конфига Hyprland ещё нет, беру за основу пример из самого Hyprland."
    [hypr.old]="Эта версия Hyprland больше не читает hyprland.conf, создаю hyprland.lua из примера. Старый файл не тронут."
    [hypr.move]="Hyprland с 0.57 читает только hyprland.lua. Перенесите туда свои клавиши и мониторы из"
    [hypr.has]="Hyprland уже запускает kasumi, конфиг не тронут."
    [backup]="копия"
    [network]="NetworkManager не запущен, но работает другая сетевая служба. Панели Wi-Fi нужен NetworkManager, переключитесь, когда будет удобно: sudo systemctl enable --now NetworkManager"
    [greeter.enable]="Включить экран входа kasumi со следующей загрузки вместо текущего дисплейного менеджера?"
    [greeter.later]="Экран входа: проверьте командой «~/.config/quickshell/scripts/greeter.sh test», потом включите: «~/.config/quickshell/scripts/greeter.sh enable»."
    [start]="Запустить kasumi сейчас?"
    [conflict]="Они тоже показывают уведомления или бар и будут мешать, уберите их из автозапуска:"
    [monitors]="dotfiles: проверьте мониторы в ~/.config/hypr/modules/monitors.lua, они настроены под ноутбук автора."
    [zsh]="dotfiles: чтобы сделать zsh основной оболочкой: chsh -s /usr/bin/zsh"
    [wall]="Выберите обои, чтобы появились ваши цвета: skwd-wall-v2"
    [wall.manual]="Чтобы взять цвета из обоев: wallust run /путь/к/картинке"
    [relogin]="Выйдите из Hyprland и войдите снова."
    [finished]="Готово." [failed]="Закончено, но вот это не получилось:"
    [next]="Дальше"
    [again]="Установщик можно спокойно запустить ещё раз."
    [dry]="Пробный запуск: ничего не меняется."
)
t() { if [ "$ui" = ru ]; then printf '%s' "${RU[$1]}"; else printf '%s' "${EN[$1]}"; fi; }

# ── Output ──
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
    bold=$'\e[1m' dim=$'\e[2m' red=$'\e[31m' green=$'\e[32m' yellow=$'\e[33m' blue=$'\e[34m' off=$'\e[0m'
else
    bold='' dim='' red='' green='' yellow='' blue='' off=''
fi
step() { printf '\n%s==> %s%s\n' "$blue$bold" "$*" "$off"; }
say() { printf '  %s\n' "$*"; }
warn() { printf '  %s%s%s\n' "$yellow" "$*" "$off"; }
die() { printf '%s%s%s\n' "$red" "$*" "$off" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }
failed=()
notes=()

# Run a command that changes something; only print it in a dry run
run() {
    if [ $dry = 1 ]; then
        printf '  %s$ %s%s\n' "$dim" "$*" "$off"
        return 0
    fi
    "$@"
}

# ask QUESTION y|n (the default, also the answer for --yes)
ask() {
    local reply hint='[y/N]'
    [ "$2" = y ] && hint='[Y/n]'
    if [ $yes = 1 ]; then [ "$2" = y ]; return; fi
    printf '\n%s%s%s %s ' "$bold" "$1" "$off" "$hint"
    read -r reply <&3 || reply=
    case ${reply:-$2} in [yYдД]*) return 0 ;; *) return 1 ;; esac
}

backup() { # backup FILE: copy it next to itself
    run cp -a "$(realpath "$1")" "$1.bak-$stamp"
    say "$(t backup): $1.bak-$stamp"
}

# ── Packages ──
# Not satisfied by anything installed (quickshell-git counts as quickshell)
missing() {
    case $1 in
        wallust) have wallust && return 1 ;;
        skwd-wall-v2-bin) have skwd-wall-v2 && return 1 ;;
        skwd-lens-bin) pacman -Qq skwd-lens >/dev/null 2>&1 && return 1 ;;
        # Another sound server is fine; asked only so that pacman does not pick jack2
        pipewire-pulse) pacman -T pulseaudio >/dev/null 2>&1 && return 1 ;;
        pipewire-jack) pacman -T jack >/dev/null 2>&1 && return 1 ;;
    esac
    ! pacman -T "$1" >/dev/null 2>&1
}
in_repo() { pacman -Si "$1" >/dev/null 2>&1; }

component_here() {
    local p
    case $1 in
        autostart) hypr_starts_shell; return ;;
        mouse) [ -f /etc/udev/rules.d/70-atk-mouse.rules ]; return ;;
        dotfiles) [ -d "$dotfiles" ]; return ;;
        core) [ -f "$dest/shell.qml" ] || return 1 ;;
    esac
    for p in ${packages[$1]}; do missing "$p" && return 1; done
    return 0
}

# Fills from_repo and from_aur for the chosen components
resolve() {
    local id p seen=' '
    from_repo=()
    from_aur=()
    for id in "${ids[@]}"; do
        [ "${chosen[$id]}" = 1 ] || continue
        for p in ${packages[$id]}; do
            case $seen in *" $p "*) continue ;; esac
            seen+="$p "
            missing "$p" || continue
            if in_repo "$p"; then from_repo+=("$p"); else from_aur+=("${aur_name[$p]:-$p}"); fi
        done
    done
    # The example config of Hyprland opens kitty: without a terminal a new user is stuck
    if [ "${chosen[autostart]}" = 1 ] && [ "${chosen[dotfiles]}" = 0 ] && ! hypr_config >/dev/null && missing kitty; then
        from_repo+=(kitty)
    fi
}

aur_helper() {
    local h
    for h in yay paru; do have "$h" && { echo "$h"; return 0; }; done
    return 1
}

get_aur_helper() {
    local h dir
    aur_helper >/dev/null && return 0
    say "$(t helper)"
    # CachyOS and others ship one in their repositories
    for h in yay paru; do
        if in_repo "$h"; then run sudo pacman -S --needed --noconfirm "$h"; return; fi
    done
    run sudo pacman -S --needed --noconfirm base-devel git || return 1
    dir=$(mktemp -d)
    run git clone -q --depth 1 https://aur.archlinux.org/yay-bin.git "$dir/yay-bin" &&
        if [ $dry = 1 ]; then run makepkg -si --noconfirm; else (cd "$dir/yay-bin" && makepkg -si --noconfirm); fi
    h=$?
    rm -rf "$dir"
    return $h
}

aur_install() {
    local h flags=(--needed --noconfirm --sudoloop)
    h=$(aur_helper) || { [ $dry = 1 ] && h=yay; } || return 1
    [ "$h" = paru ] && flags+=(--skipreview)
    run "$h" -S "${flags[@]}" "$1"
}

# Link-time optimisation of wallust needs more than 4 GB of memory and gains next to nothing
export CARGO_PROFILE_RELEASE_LTO=false

# ── Hyprland config ──
# Hyprland 0.55 brought hyprland.lua, 0.57 stopped reading hyprland.conf
hypr_reads_conf() {
    local v
    v=$(pacman -Q hyprland 2>/dev/null | cut -d' ' -f2)
    [ -n "$v" ] && [ "$(vercmp "$v" 0.57)" -lt 0 ]
}
hypr_config() { # path of the main config that Hyprland reads
    if [ -f "$config/hypr/hyprland.lua" ]; then
        echo "$config/hypr/hyprland.lua"
    elif [ -f "$config/hypr/hyprland.conf" ] && hypr_reads_conf; then
        echo "$config/hypr/hyprland.conf"
    else
        return 1
    fi
}
hypr_text() { # hypr_text REGEX: matching lines of the config, comments left out
    local main
    main=$(hypr_config) || return 1
    grep -RhsE --include="*.${main##*.}" "$1" "$config/hypr/" | grep -vE '^[[:space:]]*(--|#)'
}
# The program itself, not "qs ipc …" and not a path such as ~/.config/quickshell/scripts/lock.sh
starts_shell() { grep -E 'exec' | grep -vE '\b(ipc|log|kill|list)\b' | grep -qE "(^|[[:space:]\"'=[]|/bin/)(quickshell|qs)([\"')]|]]|[[:space:]]*\$|[[:space:]]+[-&#])"; }
hypr_starts_shell() { hypr_text exec | starts_shell; }

hypr_locks() { hypr_text 'swayidle|hypridle' | grep -q .; }

setup_autostart() {
    local main own example=/usr/share/hypr/hyprland.lua shell='' idle='' lock=$dest/scripts/lock.sh body=''
    [ "${chosen[autostart]}" = 1 ] && ! hypr_starts_shell && shell=qs
    [ "${chosen[lock]}" = 1 ] && ! hypr_locks && idle=1
    if [ -z "$shell$idle" ]; then
        say "$(t hypr.has)"
        return 0
    fi
    if ! main=$(hypr_config); then
        if [ -f "$config/hypr/hyprland.conf" ]; then
            say "$(t hypr.old)"
            notes+=("$(t hypr.move) $config/hypr/hyprland.conf")
        else
            say "$(t hypr.none)"
        fi
        main=$config/hypr/hyprland.lua
        run mkdir -p "$config/hypr"
        if [ $dry = 0 ]; then
            if [ -f "$example" ]; then grep -v 'autogenerated' "$example" >"$main"; else : >"$main"; fi
        fi
    else
        backup "$main"
    fi
    # The file from an earlier run is written anew, so keep what it already started
    own=$config/hypr/kasumi.${main##*.}
    if [ -f "$own" ]; then
        backup "$own"
        grep -vE '^[[:space:]]*(--|#)' "$own" | starts_shell && shell=qs
        grep -vE '^[[:space:]]*(--|#)' "$own" | grep -q swayidle && idle=1
    fi
    have uwsm && [ -n "$shell" ] && shell="uwsm app -- qs"
    [ -n "$idle" ] && idle="swayidle -w timeout 300 '$lock' before-sleep '$lock'"
    hypr_changed=1
    say "$main"
    [ $dry = 1 ] && return 0
    if [[ $main == *.lua ]]; then
        [ -n "$shell" ] && body+="	hl.exec_cmd(\"$shell\")"$'\n'
        [ -n "$idle" ] && body+="	hl.exec_cmd([[$idle]])"$'\n'
        cat >"$own" <<LUA
-- Written by the kasumi installer and loaded from hyprland.lua.
hl.on("hyprland.start", function()
${body}end)

-- Panels are animated by the shell itself
hl.layer_rule({ name = "quickshell-no-anim", match = { namespace = "^qs-.*" }, no_anim = true })

-- Keys you may want, remove the dashes to turn them on:
-- hl.bind("SUPER + D", hl.dsp.exec_cmd("qs ipc call launcher toggle"))          -- app launcher
-- hl.bind("SUPER + I", hl.dsp.exec_cmd("qs ipc call launcher links"))           -- quick links
-- hl.bind("SUPER + P", hl.dsp.exec_cmd("qs ipc call power toggle"))             -- power menu
-- hl.bind("SUPER + slash", hl.dsp.exec_cmd("qs ipc call binds toggle"))         -- keybind cheatsheet
-- hl.bind("SUPER + SHIFT + I", hl.dsp.exec_cmd("qs ipc call settings toggle"))   -- settings
-- hl.bind("CTRL + SHIFT + Escape", hl.dsp.exec_cmd("qs ipc call settings open tasks")) -- task manager
-- hl.bind("SUPER + B", hl.dsp.exec_cmd("$lock"))  -- lock
-- hl.bind("SUPER + N", hl.dsp.exec_cmd("qs ipc call notifications toggle"))     -- notifications
-- hl.bind("SUPER + W", hl.dsp.exec_cmd("skwd-wall-v2"))                         -- wallpaper picker
LUA
        grep -q 'hypr/kasumi.lua' "$main" ||
            printf '\ndofile(os.getenv("HOME") .. "/.config/hypr/kasumi.lua") -- kasumi\n' >>"$main"
        # Hyprland options changed in kasumi's settings window; loaded last
        grep -q 'kasumi-settings.lua' "$main" ||
            printf '%s\n' 'pcall(dofile, os.getenv("HOME") .. "/.config/hypr/kasumi-settings.lua") -- kasumi settings' >>"$main"
    else
        {
            printf '# Written by the kasumi installer and loaded from hyprland.conf.\n'
            [ -n "$shell" ] && printf 'exec-once = %s\n' "$shell"
            [ -n "$idle" ] && printf 'exec-once = %s\n' "$idle"
        } >"$own"
        grep -q 'hypr/kasumi.conf' "$main" ||
            printf '\nsource = ~/.config/hypr/kasumi.conf # kasumi\n' >>"$main"
    fi
}

# ── wallust: make it write ~/.cache/wallust/colors.json ──
setup_wallust() {
    local dir=$config/wallust n
    if grep -qs 'wallust/colors.json' "$dir/wallust.toml"; then return 0; fi
    say "$dir/wallust.toml"
    [ -f "$dir/wallust.toml" ] && backup "$dir/wallust.toml"
    [ $dry = 1 ] && return 0
    mkdir -p "$dir/templates" "${XDG_CACHE_HOME:-$HOME/.cache}/wallust"
    {
        printf '{\n    "background": "{{background}}",\n    "foreground": "{{foreground}}"'
        for n in {0..15}; do printf ',\n    "color%s": "{{color%s}}"' "$n" "$n"; done
        printf '\n}\n'
    } >"$dir/templates/kasumi.json"
    local entry='kasumi = { src = "kasumi.json", dst = "~/.cache/wallust/colors.json" }'
    if [ ! -f "$dir/wallust.toml" ]; then
        printf '%s\n' 'backend = "fastresize"' 'color_space = "lch"' 'palette = "dark"' 'check_contrast = true' '' \
            '[templates]' "$entry" >"$dir/wallust.toml"
    elif grep -q '^\[templates\]' "$dir/wallust.toml"; then
        sed -i "/^\[templates\]/a $entry" "$dir/wallust.toml"
    else
        printf '\n[templates]\n%s\n' "$entry" >>"$dir/wallust.toml"
    fi
}

# ── skwd-wall: run wallust after every wallpaper change ──
setup_skwd() {
    local file=$config/skwd-wall-v2/config.json wallust
    run systemctl --user daemon-reload
    if have wallust && ! grep -qs 'wallust run' "$file"; then
        say "$file"
        [ -f "$file" ] && backup "$file"
        wallust=$(command -v wallust)
        [ "$wallust" = /usr/bin/wallust ] && wallust=wallust
        [ $dry = 1 ] || python3 - "$file" "$wallust" <<'PY' || return 1
import json, os, sys
path, wallust = sys.argv[1:]
try:
    data = json.load(open(path, encoding="utf-8"))
except FileNotFoundError:
    data = {}
data.setdefault("postProcessing", []).append({"type": "all", "command": wallust + " run --dynamic-threshold %path%"})
os.makedirs(os.path.dirname(path), exist_ok=True)
with open(path, "w", encoding="utf-8") as f:
    json.dump(data, f, ensure_ascii=False, indent=2)
PY
    fi
    run systemctl --user enable skwd-walld.service && run systemctl --user restart skwd-walld.service
}

# ── kasumi itself ──
shell_state() { # keep | update | clone | moved
    if [ ! -e "$dest" ]; then echo clone; return; fi
    if [ -f "$dest/shell.qml" ] && [ -f "$dest/scripts/lock.sh" ]; then
        # A development copy (another branch or local changes) is not touched
        if [ "$(git -C "$dest" branch --show-current 2>/dev/null)" = main ] &&
            [ -z "$(git -C "$dest" status --porcelain 2>/dev/null)" ]; then
            echo update
        else
            echo keep
        fi
        return
    fi
    echo moved
}

get_shell() {
    case $(shell_state) in
        keep) say "$dest: $(t plan.keep)" ;;
        update) run git -C "$dest" pull --ff-only -q || warn "git pull" ;;
        clone) run git clone -q "$repo" "$dest" ;;
        moved) run mv "$dest" "$dest.bak-$stamp" && run git clone -q "$repo" "$dest" ;;
    esac
}

# ── dotfiles ──
setup_dotfiles() {
    local d target custom=$HOME/.oh-my-zsh/custom name url
    if [ -d "$dotfiles/.git" ]; then
        say "$dotfiles: $(t plan.keep)"
    else
        [ -e "$dotfiles" ] && run mv "$dotfiles" "$dotfiles.bak-$stamp"
        run git clone -q --recursive "$dotfiles_repo" "$dotfiles" || return 1
    fi
    for d in cava fastfetch hypr kitty nvim wallust waypaper yazi .zshrc; do
        target=$config/$d
        [ "$d" = .zshrc ] && target=$HOME/.zshrc
        if [ -L "$target" ]; then
            case $(readlink -f "$target") in "$(readlink -f "$dotfiles")"/*) continue ;; esac
        fi
        if [ -e "$target" ] || [ -L "$target" ]; then
            run mv "$target" "$target.bak-$stamp"
            say "$(t backup): $target.bak-$stamp"
        fi
    done
    while read -r name url; do
        [ -d "$name" ] || run git clone -q --depth 1 "$url" "$name"
    done <<LIST
$HOME/.oh-my-zsh https://github.com/ohmyzsh/ohmyzsh.git
$custom/themes/powerlevel10k https://github.com/romkatv/powerlevel10k.git
$custom/plugins/zsh-autosuggestions https://github.com/zsh-users/zsh-autosuggestions.git
$custom/plugins/zsh-syntax-highlighting https://github.com/zsh-users/zsh-syntax-highlighting.git
$custom/plugins/zsh-completions https://github.com/zsh-users/zsh-completions.git
$custom/plugins/you-should-use https://github.com/MichaelAquilina/zsh-you-should-use.git
LIST
    run "$dotfiles/install" || return 1
    notes+=("$(t monitors)")
    [[ ${SHELL:-} == */zsh ]] || notes+=("$(t zsh)")
}

setup_network() {
    systemctl -q is-active NetworkManager.service 2>/dev/null && return 0
    local s
    for s in systemd-networkd iwd dhcpcd connman; do
        if systemctl -q is-active "$s.service" 2>/dev/null; then notes+=("$(t network)"); return 0; fi
    done
    run sudo systemctl enable --now NetworkManager.service
}

setup_greeter() {
    run "$dest/scripts/greeter.sh" install || return 1
    if have kwalletd6 || have gnome-keyring-daemon; then run "$dest/scripts/greeter.sh" keyring; fi
    # Already in use: nothing to ask
    if [ "$(readlink -f /etc/systemd/system/display-manager.service)" = /usr/lib/systemd/system/greetd.service ]; then
        return 0
    elif ask "$(t greeter.enable)" n; then
        run "$dest/scripts/greeter.sh" enable
    else
        notes+=("$(t greeter.later)")
    fi
}

# ── Menu ──
pad() { # pad TEXT WIDTH: by characters, not bytes
    local n=$(($2 - ${#1}))
    printf '%s' "$1"
    [ $n -gt 0 ] && printf '%*s' "$n" ''
}

declare -A present=()
menu_draw() {
    local i id mark colour cursor
    printf '%s%s%s\n\n' "$bold" "$(t title)" "$off"
    for i in "${!ids[@]}"; do
        id=${ids[$i]}
        if [ "${chosen[$id]}" = 1 ]; then mark='[x]'; else mark='[ ]'; fi
        case ${kind[$id]} in required) colour=$bold ;; recommended) colour=$green ;; *) colour=$dim ;; esac
        if [ "$i" = "$at" ]; then cursor="$bold>"; else cursor=' '; fi
        printf '%s %s ' "$cursor" "$mark"
        pad "$(t "$id")" 40
        printf '%s%s' "$off" "$colour"
        pad "$(t "${kind[$id]}")" 15
        printf '%s%s%s\n' "$off" "${present[$id]:+$dim$(t here)}" "$off"
    done
    printf '\n%s%s%s\n\n%s%s%s\n' "$blue" "$(t "${ids[$at]}.about")" "$off" "$dim" "$(t keys)" "$off"
}

menu() {
    local at=0 key rest id height=$((${#ids[@]} + 6)) first=1
    for id in "${ids[@]}"; do component_here "$id" && present[$id]=1; done
    # Long lines are cut instead of wrapped, so that redrawing stays in place
    printf '\e[?25l\e[?7l'
    trap 'printf "\e[?25h\e[?7h"' EXIT
    trap 'exit 130' INT TERM
    while :; do
        [ $first = 1 ] || printf '\e[%dA\e[J' "$height"
        first=0
        menu_draw
        IFS= read -rsn1 key <&3 || key=q
        if [ "$key" = $'\e' ]; then
            rest=
            read -rsn2 -t 0.05 rest <&3
            key=$key$rest
        fi
        case $key in
            $'\e[A' | $'\eOA' | k) at=$(((at + ${#ids[@]} - 1) % ${#ids[@]})) ;;
            $'\e[B' | $'\eOB' | j) at=$(((at + 1) % ${#ids[@]})) ;;
            ' ')
                id=${ids[$at]}
                [ "${kind[$id]}" = required ] || chosen[$id]=$((1 - chosen[$id]))
                ;;
            a) for id in "${ids[@]}"; do chosen[$id]=1; done ;;
            r) defaults ;;
            l) if [ "$ui" = ru ]; then ui=en; else ui=ru; fi ;;
            '') break ;;
            q | $'\e') printf '\e[?25h\e[?7h'; say "$(t cancelled)"; exit 0 ;;
        esac
    done
    printf '\e[?25h\e[?7h'
}

defaults() {
    local id
    for id in "${ids[@]}"; do
        if [ "${kind[$id]}" = optional ]; then chosen[$id]=0; else chosen[$id]=1; fi
    done
}

select_ids() { # select_ids LIST 0|1
    local id
    for id in ${1//,/ }; do
        [ -n "${kind[$id]:-}" ] || die "$(t unknown): $id (${ids[*]})"
        [ "${kind[$id]}" = required ] || chosen[$id]=$2
    done
}

show_plan() {
    local p state
    step "$(t plan)"
    if [ ${#from_repo[@]} -gt 0 ]; then say "$(t plan.repo): ${bold}${from_repo[*]}${off}"; fi
    if [ ${#from_aur[@]} -gt 0 ]; then
        say "$(t plan.aur):"
        for p in "${from_aur[@]}"; do say "    ${bold}$p${off}  ${dim}https://aur.archlinux.org/packages/$p${off}"; done
        aur_helper >/dev/null || say "$(t plan.helper): ${bold}yay${off}"
    fi
    if [ $nodb = 1 ]; then
        warn "$(t plan.nodb)"
    elif [ ${#from_repo[@]} -eq 0 ] && [ ${#from_aur[@]} -eq 0 ]; then
        say "$(t plan.nothing)"
    fi
    state=$(shell_state)
    if [ "$state" = moved ]; then
        warn "$(t plan.shell) $dest: $(t plan.moved) $dest.bak-$stamp"
    else
        say "$(t plan.shell) $dest: $(t "plan.$state")"
    fi
    for p in "${ids[@]}"; do
        [ "${chosen[$p]}" = 1 ] && [ "$p" != core ] && say "${green}+${off} $(t "$p")"
    done
}

component() { # component ID FUNCTION: run the setup if chosen, note a failure
    [ "${chosen[$1]}" = 1 ] || return 0
    printf '\n  %s%s%s\n' "$bold" "$(t "$1")" "$off"
    "$2" || failed+=("$(t "$1")")
}
setup_bluetooth() { run sudo systemctl enable --now bluetooth.service; }
setup_mouse() {
    run sudo install -Dm644 "$dest/scripts/udev/70-atk-mouse.rules" /etc/udev/rules.d/70-atk-mouse.rules &&
        run sudo udevadm control --reload && run sudo udevadm trigger --subsystem-match=hidraw
}

main() {
    local p flags n
    while [ $# -gt 0 ]; do
        case $1 in
            --dry-run) dry=1 ;;
            --yes | -y) yes=1 ;;
            --lang) shift; ui=${1:-} ;;
            --with) shift; with=${1:-} ;;
            --without) shift; without=${1:-} ;;
            --list) for p in "${ids[@]}"; do printf '%-12s %-12s %s\n' "$p" "${kind[$p]}" "${EN[$p]}"; done; exit 0 ;;
            *) sed -n '2,/^set -u/{/^#/s/^# \{0,1\}//p}' "${BASH_SOURCE[0]}"; exit 1 ;;
        esac
        shift
    done

    [ "$(id -u)" -ne 0 ] || die "$(t root)"
    have pacman || die "$(t arch)"
    defaults
    select_ids "$with" 1
    select_ids "$without" 0

    # Questions go to the terminal even if the script itself comes through a pipe
    if [ $yes = 0 ]; then
        { exec 3</dev/tty; } 2>/dev/null || die "$(t notty)"
        menu
    fi
    [ $dry = 1 ] && printf '\n%s%s%s\n' "$yellow" "$(t dry)" "$off"

    nodb=0
    hypr_changed=0
    in_repo pacman || nodb=1
    if [ $nodb = 1 ]; then
        from_repo=()
        from_aur=()
    else
        resolve
    fi
    show_plan
    ask "$(t go)" y || { say "$(t cancelled)"; exit 0; }

    # ── Packages ──
    flags=(-S)
    if [ ${#from_repo[@]} -gt 0 ] || [ ${#from_aur[@]} -gt 0 ] || [ $nodb = 1 ]; then
        ask "$(t upgrade)" y && flags=(-Syu)
        step "$(t s.packages)"
        if [ $nodb = 1 ]; then
            run sudo pacman -Syu --noconfirm || die "$(t need.failed)"
            flags=(-S)
            [ $dry = 1 ] || in_repo pacman || die "$(t need.failed)"
            resolve
        fi
        if [ ${#from_repo[@]} -gt 0 ] || [ "${flags[0]}" = -Syu ]; then
            if ! run sudo pacman "${flags[@]}" --needed --noconfirm "${from_repo[@]}"; then
                # One bad package must not stop the rest
                for p in "${from_repo[@]}"; do run sudo pacman -S --needed --noconfirm "$p" || failed+=("$p"); done
            fi
        fi
        if [ ${#from_aur[@]} -gt 0 ]; then
            step "$(t s.aur)"
            if get_aur_helper; then
                for p in "${from_aur[@]}"; do
                    aur_install "$p" && continue
                    [ "$p" = wallust ] || failed+=("$p")
                done
            else
                for p in "${from_aur[@]}"; do [ "$p" = wallust ] || failed+=("$p"); done
            fi
            if [[ " ${from_aur[*]} " == *" wallust "* ]] && [ $dry = 0 ] && ! have wallust; then
                warn "$(t cargo)"
                have cargo || sudo pacman -S --needed --noconfirm rust
                # Version 4 has another config format
                if cargo install --locked --version '^3.5' wallust; then
                    export PATH=$HOME/.cargo/bin:$PATH
                else
                    failed+=(wallust)
                fi
            fi
        fi
        if [ $dry = 0 ]; then
            for p in ${packages[core]}; do missing "$p" && die "$p: $(t need.failed)"; done
        fi
    fi

    # ── Files and services ──
    step "$(t s.shell)"
    get_shell || die "$repo"
    step "$(t s.setup)"
    setup_network
    component dotfiles setup_dotfiles
    if [ "${chosen[wallust]}" = 1 ] && { have wallust || [ $dry = 1 ]; }; then component wallust setup_wallust; fi
    if [ "${chosen[skwd]}" = 1 ] && { have skwd-wall-v2 || [ $dry = 1 ]; }; then component skwd setup_skwd; fi
    if [ "${chosen[autostart]}" = 1 ]; then
        component autostart setup_autostart
    else
        component lock setup_autostart
    fi
    component bluetooth setup_bluetooth
    component mouse setup_mouse
    component greeter setup_greeter

    # ── Afterwards ──
    n=$(hypr_text '\b(waybar|dunst|mako|swaync)\b' | grep -oE '\b(waybar|dunst|mako|swaync)\b' | sort -u | paste -sd' ')
    [ -n "$n" ] && notes+=("$(t conflict) $n")
    if [ "${chosen[wallust]}" = 1 ] && [ ! -f "${XDG_CACHE_HOME:-$HOME/.cache}/wallust/colors.json" ]; then
        if [ "${chosen[skwd]}" = 1 ]; then notes+=("$(t wall)"); else notes+=("$(t wall.manual)"); fi
    fi
    if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] && ! pgrep -x 'qs|quickshell' >/dev/null; then
        if ask "$(t start)" y; then run qs -d; fi
    elif [ $hypr_changed = 1 ]; then
        notes+=("$(t relogin)")
    fi

    if [ ${#failed[@]} -gt 0 ]; then
        step "$(t failed)"
        for p in "${failed[@]}"; do printf '  %s- %s%s\n' "$red" "$p" "$off"; done
        say "$(t again)"
    else
        step "$(t finished)"
    fi
    if [ ${#notes[@]} -gt 0 ]; then
        printf '\n  %s%s:%s\n' "$bold" "$(t next)" "$off"
        for p in "${notes[@]}"; do say "• $p"; done
    fi
    [ ${#failed[@]} -eq 0 ]
}

main "$@"
