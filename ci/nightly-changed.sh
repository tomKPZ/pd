#!/usr/bin/env bash
# Nightly: decide whether the suite needs to run.  A scheduled run is skipped
# when the last successful nightly run on this branch tested the same commit;
# a manual run always goes ahead.  Writes run=true|false to $GITHUB_OUTPUT.
# Needs GH_TOKEN with actions: read.
set -euo pipefail

run=true
if [ "$GITHUB_EVENT_NAME" = schedule ]; then
    last=$(gh api "repos/$GITHUB_REPOSITORY/actions/workflows/nightly.yml/runs?branch=$GITHUB_REF_NAME&status=success&per_page=1" \
        --jq '.workflow_runs[0].head_sha // ""')
    if [ "$last" = "$GITHUB_SHA" ]; then
        run=false
        echo "the last successful nightly run already tested $GITHUB_SHA; skipping"
    else
        echo "last successful nightly run tested ${last:-nothing}; testing $GITHUB_SHA"
    fi
fi
echo "run=$run" >>"$GITHUB_OUTPUT"
