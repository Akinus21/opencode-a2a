#!/bin/sh
set -e

# Start OpenCode's own server first, wait for it to be ready.
opencode serve --hostname 127.0.0.1 --port 4096 &
OPENCODE_PID=$!

# Simple readiness wait — retry a few times rather than a fixed sleep,
# since OpenCode's startup time isn't something we've verified precisely.
for i in $(seq 1 15); do
  if curl -sf http://127.0.0.1:4096 >/dev/null 2>&1; then
    break
  fi
  sleep 1
done

# opencode-a2a itself, per the verified README — configured entirely
# via environment variables (set in the compose file), not CLI flags.
# A2A_HOST must be 0.0.0.0 (compose sets this) so Hermes, running in a
# different container, can actually reach it — the README's own example
# uses 127.0.0.1, which only works for same-container callers.
exec opencode-a2a serve