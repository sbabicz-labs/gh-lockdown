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

echo ok
