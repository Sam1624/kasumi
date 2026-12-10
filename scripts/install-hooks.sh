#!/bin/sh
# Use the hooks from scripts/hooks (qmllint + translation check) in this repository.
cd "$(dirname "$0")/.." && git config core.hooksPath scripts/hooks && echo "Hooks enabled: scripts/hooks"
