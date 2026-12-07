#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
./docker_build.sh 2>&1 | tee ./docker_build.log
./clean.sh
./launch.sh
./enter.sh
