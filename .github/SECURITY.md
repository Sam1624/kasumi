# Security policy

## Supported versions

Only the latest [release](https://github.com/Sam1624/kasumi/releases) gets
fixes. `main` always points at it, so `git -C ~/.config/quickshell pull` is
the way to update.

## Reporting a vulnerability

Please do **not** open a public issue. Report it privately instead: the
repository's **Security** tab → **Report a vulnerability**. English or Russian
is fine.

Say what is affected, how to reproduce it, and what an attacker could do. You
will get an answer within a week, and a fix in a release as soon as there is
one. You are credited in the release notes unless you would rather not be.

## What matters most

kasumi runs as your user, but a few parts touch the system and deserve a
closer look:

- **The login screen** (`greeter.qml`, `greeter/`, `scripts/greeter.sh`): runs
  under greetd before anyone has logged in, and installs files into `/etc` and
  `/var/lib`.
- **The lock screen** (`modules/lock/`): authenticates through PAM; anything
  that lets a locked session be unlocked without the password is a
  vulnerability.
- **The installer** now lives in its own repository,
  [kasumi-installer](https://github.com/Sam1624/kasumi-installer); report its
  issues there. `install.sh` here only downloads and starts it.
- **Commands built from input**: the launcher runs commands, and services call
  out to `wttr.in` and LRCLIB; anything that lets a file name, a window title,
  a notification or a network reply run code is in scope.
