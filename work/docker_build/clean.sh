#!/usr/bin/env bash
set -euo pipefail

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)
id=$(docker container ls --all --no-trunc --filter 'name=^/joint$' --format '{{.ID}}')
[[ -n "$id" ]] || exit 0

if [[ ! "$id" =~ ^[[:xdigit:]]{64}$ ]]; then
  printf '%s\n' 'Refusing to clean up: expected exactly one full container ID.' >&2
  exit 1
fi

# Compare the exact name, original image, and bind mount. The mount check also
# identifies containers created before the project label was introduced.
metadata=$(docker container inspect --format '{{.Name}}{{println}}{{.State.Status}}{{println}}{{.Config.Image}}{{println}}{{with index .Config.Labels "org.jointj.project"}}{{.}}{{end}}{{println}}source={{range .Mounts}}{{if and (eq .Type "bind") (eq .Destination "/home/ubuntu/polyfem")}}{{.Source}}{{end}}{{end}}' "$id")
{
  IFS= read -r name
  IFS= read -r status
  IFS= read -r image
  IFS= read -r label
  IFS= read -r source
} <<< "$metadata"

if [[ "$name" != /joint || "$image" != joint || "$source" != "source=$root" ||
      ( -n "$label" && "$label" != jointj ) ]]; then
  printf '%s\n' 'Refusing to remove joint: ownership by this checkout could not be verified.' >&2
  exit 1
fi

case "$status" in
  created|exited)
    # No --force or --volumes. Docker will also reject removal if it has started.
    docker container rm "$id"
    ;;
  *)
    printf 'Refusing to remove joint while it is %s.\n' "$status" >&2
    exit 1
    ;;
esac
