# Not copied from nektos/act: our own docker-workspace case of act-compat.yml.
FROM node:24-bookworm-slim
ENTRYPOINT ["/bin/sh", "-ec", "grep -qx from-job sub/file; grep -qx from-job \"$GITHUB_WORKSPACE/sub/file\"; echo from-action > sub/back-action"]
