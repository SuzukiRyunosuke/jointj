#!/usr/bin/env bash
set -euo pipefail

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)
docker run \
  -it \
  -d \
  --name joint \
  --label org.jointj.project=jointj \
  --mount "type=bind,source=$root,target=/home/ubuntu/polyfem" \
  joint \
  /usr/bin/bash
