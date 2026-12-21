# Copied from nektos/act pkg/runner/testdata/actions/docker-local-noargs/Dockerfile at 9ae6f100 (MIT, see LICENSE in the act directory)
# Container image that runs your code
FROM node:24-bookworm-slim

# Copies your code file from your action repository to the filesystem path `/` of the container
COPY entrypoint.sh /entrypoint.sh

# Code file to execute when the docker container starts up (`entrypoint.sh`)
ENTRYPOINT ["/entrypoint.sh"]
