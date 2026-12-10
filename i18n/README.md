# Translations

Every user-facing string of the shell lives in this folder, one JSON file per
language. The language is picked in **Dashboard → Settings → Language** (or with
`qs ipc call i18n set <code>`); edits to these files are applied live.

```
i18n/
  en.json   reference language — every key must exist here
  ru.json
```

## File format

```jsonc
{
  "_meta": {
    "name": "English",        // shown in the language picker
    "locale": "en_US",        // Qt locale for dates, month and weekday names
    "plural": "one-other"     // plural rule, see below
  },
  "battery": {
    "low": "Low battery: {n}%",                         // {placeholders}
    "left": "{time} left"
  },
  "notifications": {
    "count": ["{n} notification", "{n} notifications"]  // plural forms
  }
}
```

Keys are nested objects and are addressed with dots in code:
`I18n.tr("battery.low", { n: 15 })`.

A string given as an array has plural forms; the form is chosen by the `n`
argument and the language's `plural` rule:

| rule                 | forms                       | languages                |
| -------------------- | --------------------------- | ------------------------ |
| `one-other`          | one, other                  | English, German, Spanish… |
| `one-other-zero-one` | 0–1, other                  | French, Portuguese (BR)  |
| `east-slavic`        | one, few, many              | Russian, Ukrainian, Belarusian |
| `none`               | single form                 | Chinese, Japanese, Korean |

New rules can be added in `pluralIndex()` in `services/I18n.qml`.

Month and weekday names are not translated by hand: they come from the Qt
locale in `_meta.locale`.

## Adding a language

1. Copy `en.json` to `<code>.json` (ISO 639-1 code: `de`, `uk`, `fr`…).
2. Fill in `_meta` and translate the values. Keep `{placeholders}` as they are.
3. Run `scripts/i18n-check.py` — it lists missing keys, keys that were left in
   English and placeholders that do not match.

The language shows up in the picker right away. Any key missing from a
translation falls back to English.

## Adding a string

1. Use it in QML through the translation service:

   ```qml
   import qs.services

   StyledText {
       text: I18n.tr("weather.feelsLike", { temp: Weather.current.feels })
   }
   ```

2. Add the key to `en.json` and to the other languages.
   `scripts/i18n-check.py --fix` copies missing keys from English into every
   file (so you only have to translate them) and keeps all files sorted.

Dates are formatted with `I18n.date(date, "dddd, d MMMM")`, month and weekday
names with `I18n.monthName(m)` / `I18n.dayName(d, short)`.

The pre-commit hook refuses commits that use a key missing from `en.json`.
