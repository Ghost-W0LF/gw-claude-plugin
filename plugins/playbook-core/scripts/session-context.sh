#!/bin/bash
# SessionStart hook: print the always-on core rules; stdout is added to context.
cat "${CLAUDE_PLUGIN_ROOT}/context/session-rules.md"

vault="${OBSIDIAN_VAULT:-$HOME/Documents/Obsidian Vault}"
if [ -d "$vault/.obsidian" ]; then
  echo "- Obsidian vault: $vault (see the obsidian-notes skill)"
fi
