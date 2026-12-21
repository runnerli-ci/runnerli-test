#!/bin/sh -l
# Copied from nektos/act pkg/runner/testdata/actions/docker-local-noargs/entrypoint.sh at 9ae6f100 (MIT, see LICENSE in the act directory)

echo "Hello $1"
time=$(date)
echo ::set-output name=time::$time
echo ::set-output name=whoami::$WHOAMI

echo "SOMEVAR=$1" >>$GITHUB_ENV
