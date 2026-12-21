#!/bin/sh
set -eu
cd "$(dirname "$0")"

case "$(uname -s)" in
    Darwin)
        # Docker Desktop translates bind mount ownership inside its Linux VM.
        # Leave the image user and socket group at their Compose defaults.
        ;;
    Linux)
        HOST_UID=$(id -u)
        HOST_GID=$(id -g)
        if [ "$HOST_UID" = 0 ]; then
            echo "Run as your regular user so project files keep your ownership." >&2
            exit 1
        fi
        if ! DOCKER_GID=$(stat -Lc %g /var/run/docker.sock); then
            echo "Start Docker Engine with a local socket at /var/run/docker.sock." >&2
            exit 1
        fi
        export HOST_UID HOST_GID DOCKER_GID
        ;;
    *)
        echo "This launcher supports macOS and Linux." >&2
        exit 1
        ;;
esac

mkdir -p "$HOME/Documents"
exec docker compose up -d --build
