# Contributing to kasumi

Thank you for wanting to help. Bug reports, ideas, translations and pull
requests are all welcome. Writing in Russian is fine too: пишите по-русски,
если так удобнее.

## Reporting a bug

Open an [issue](https://github.com/Sam1624/kasumi/issues/new/choose) with the
bug form. What helps most:

- what you did, what you expected and what happened instead;
- versions: `git -C ~/.config/quickshell describe --tags`, `qs --version`,
  `hyprctl version | head -1`;
- the log: `qs log` (only the part around the problem).

Security problems go through the private report instead, see
[SECURITY.md](SECURITY.md).

## Suggesting a feature

Open an issue with the feature form first, before writing code: it saves you
time if the idea does not fit or is already planned.

## Working on the code

```sh
git clone https://github.com/Sam1624/kasumi ~/src/kasumi
qs -p ~/src/kasumi          # run it next to your own shell
~/src/kasumi/scripts/install-hooks.sh
```

If you use kasumi as your shell, you can work in `~/.config/quickshell`
directly: Quickshell reloads on every save. A new service or a new inline
`component X:` needs a restart: `qs ipc call shell restart`.

Before you commit:

- `scripts/lint.sh [files]` — qmllint; the pre-commit hook runs it on changed
  files;
- `scripts/format.sh [files]` — qmlformat;
- `python3 scripts/i18n-check.py` — every key used in the code must be in both
  `i18n/en.json` and `i18n/ru.json`.

### House rules

- **Every visible string goes through `I18n.tr("area.key")`** with the key in
  both `en.json` and `ru.json`. If you cannot write Russian, add the English
  text to both files and say so in the pull request.
- **Comments and commit messages are in English.**
- **Widgets never poll the system themselves.** They show properties of a
  service in `services/`, and a service that polls runs only while something
  shows it (`Watch { target: …; when: … }`).
- **Colours come from `Theme`**, which follows the wallust palette. Do not
  hard-code colours.
- **New settings** go into `config/Config.qml` with a comment and get a row in
  the settings window.
- Keep a change to one thing. A fix and a refactor are two pull requests.

### Commit messages

`area: what changed, in lowercase`, then an empty line and a few lines on why.
For example:

```
lyrics widget: the line being sung takes the accent colour

It used the text colour, so it did not change with the wallpaper.
```

## Pull requests

Open them against `main`. `main` only moves with releases, so an accepted pull
request is merged into the development branch and reaches `main` with the next
release; you are credited in its notes.

Describe what the change does and how you checked it. A screenshot or a short
recording helps a lot for anything visible.

By contributing you agree that your work is published under the project's
[MIT license](../LICENSE), and that you follow the
[code of conduct](CODE_OF_CONDUCT.md).
