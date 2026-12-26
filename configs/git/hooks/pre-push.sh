#!/usr/bin/env bash

# Block pushes initiated by AI agents
if [ "${ANTIGRAVITY_AGENT:-}" = "1" ]; then
  printf "\n\033[1;31m[ERROR] Push rejected: AI agents are not permitted to push directly.\033[0m\n"
  printf "Please let the user run 'git push' manually.\n\n"
  exit 1
fi
