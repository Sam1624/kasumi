# Languages

The UI is translated into English and Russian. The language is chosen in the settings
window (Date, time & language) or in the dashboard's Settings tab; the default comes from
`Config.language`, or the system locale if that is empty. Strings live in `i18n/<code>.json`
and edits apply live. How to add a language or a new string — see
[i18n/README.md](../i18n/README.md); `scripts/i18n-check.py` reports missing and untranslated keys.
