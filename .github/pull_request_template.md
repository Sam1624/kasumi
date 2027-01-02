<!-- English or Russian, whichever is easier · Можно по-английски или по-русски -->

## What and why

<!-- What the change does and the problem it solves. Link the issue: Fixes #123 -->

## How I checked it

<!-- Screenshots or a short recording for anything visible -->

## Checklist

- [ ] `scripts/lint.sh` shows no new warnings for the changed files
- [ ] Visible text goes through `I18n.tr`, keys are in `i18n/en.json` and `i18n/ru.json` (`python3 scripts/i18n-check.py`)
- [ ] Comments and commit messages are in English
- [ ] No new polling in widgets: they show a service's properties
- [ ] Tried with the running shell (`qs ipc call shell restart` after new services or inline components)
