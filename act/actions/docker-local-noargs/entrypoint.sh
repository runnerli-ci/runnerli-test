#!/bin/sh -l
# Copied from nektos/act pkg/runner/testdata/actions/docker-local-noargs/entrypoint.sh at 9ae6f100 (MIT, see LICENSE in the act directory)
# Adapted: `::set-output` became GITHUB_OUTPUT; Forgejo's runner ignores the command (runner-test/demo run 208, 2026-12-21).

echo "Hello $1"
time=$(date)
echo "time=$time" >> "$GITHUB_OUTPUT"
echo "whoami=$WHOAMI" >> "$GITHUB_OUTPUT"

echo "SOMEVAR=$1" >>$GITHUB_ENV
