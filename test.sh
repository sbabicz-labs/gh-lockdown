#!/usr/bin/env bash
# Self-check for the drift comparison. No network: state() is stubbed.
cd "$(dirname "$0")" && source ./gh-lockdown
set +e

state() { want; }
audit x/y >/dev/null || { echo "FAIL: a locked-down repo was reported as drifting"; exit 1; }

state() { want | sed 's/^issues=false/issues=true/'; }
audit x/y >/dev/null && { echo "FAIL: drift not detected"; exit 1; }

state() { want | grep -v '^wiki='; }
audit x/y >/dev/null && { echo "FAIL: a setting the API did not return passed"; exit 1; }

state() { return 1; }
audit x/y 2>/dev/null && { echo "FAIL: an unreadable repo passed"; exit 1; }

actions=local
state() { actions=off want; }
audit x/y >/dev/null && { echo "FAIL: --actions=local accepted Actions being off"; exit 1; }
state() { want | sed 's/^actions_pinned_to_hash=true/actions_pinned_to_hash=false/'; }
audit x/y >/dev/null && { echo "FAIL: --actions=local accepted actions that are not pinned to a hash"; exit 1; }
actions=off

# The tag ruleset check, against canned API answers. Needs jq; skipped without it.
if command -v jq >/dev/null; then
  good=$(ruleset_json)
  [ "$(echo "$good" | jq "$tags_locked")" = true ] || { echo "FAIL: our own ruleset is not seen as locked"; exit 1; }
  for weaker in 's/"active"/"disabled"/' 's/"bypass_actors": \[\]/"bypass_actors": [{"actor_id": 5}]/' \
      's/{"type": "update"}, //' 's/{"type": "deletion"}, //' 's|"~ALL"|"refs/tags/v*"|'; do
    bad=$(echo "$good" | sed "$weaker")
    [ "$bad" != "$good" ] && [ "$(echo "$bad" | jq "$tags_locked")" = false ] ||
      { echo "FAIL: a weakened tag ruleset passed: $weaker"; exit 1; }
  done
fi

echo ok
