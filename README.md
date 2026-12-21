# maclinux-subsystem for macOS and Linux

Run an Ubuntu Noble development shell in Docker on **macOS or Linux**, including Ubuntu. The same setup supports **AMD64 (Intel and AMD)** and **ARM64 (including Apple silicon)**. Development tools stay in the container, and your projects stay on the host under `~/Documents`.

## Start on macOS or Linux

Use Docker Engine with the Compose plugin on Ubuntu or Docker Desktop on macOS. On Ubuntu, the launcher expects a local Docker socket at `/var/run/docker.sock` that your regular user can access. Run these commands from the repository as that user.

```sh
docker info
docker compose version
./start.sh
```

On Linux, the launcher matches the container user's UID and primary GID to yours for writable project files and adds the Docker socket's group. On macOS it keeps the Docker Desktop defaults.

Docker selects the CPU architecture automatically. The build runs Go, kubectl, kubelogin and k9s to verify the binaries.

| Host CPU | Container platform |
| --- | --- |
| Intel or AMD 64-bit (x86_64), including Intel Macs | `linux/amd64` |
| Apple silicon or ARM64 Linux (aarch64) | `linux/arm64` |

## Open a shell

Replace any existing `linux` alias with this function in your host's `~/.bashrc` or `~/.zshrc` and open a new terminal.

```sh
linux() {
    case "$PWD" in
        "$HOME/Documents"|"$HOME/Documents/"*) docker exec -it -w "$PWD" ubuntu-noble bash ;;
        *) docker exec -it ubuntu-noble bash ;;
    esac
}
```

Run `linux` from a project under `~/Documents` to open the same directory in the container. Elsewhere it opens `/home/ubuntu`. Type `exit` to leave the shell. The container keeps running.

For additional system packages, add a Dockerfile instruction such as `RUN apt-get update && apt-get install -y htop` before `USER ubuntu`, then rerun `./start.sh`. Packages installed interactively survive restarts but disappear when the container is replaced.

## Installed Tools

The container comes pre-installed with:

- **.NET SDK** - Versions 8.0 and 9.0 with Entity Framework Core CLI
- **Go** - Version 1.25.1
- **Node.js** - Version 22.x
- **Neovim** - Latest version built from source
- **Azure CLI** - For managing Azure resources
- **Docker CLI** - Connects to host Docker daemon
- **kubectl, kubelogin, k9s** - Kubernetes tools
- **git, gh** - Version control and GitHub CLI
- **Development utilities** - jq, bat, pandoc, tree, ripgrep, fd-find, fzf, and standard network tools

## Personal Configuration

Personal configuration files (bash aliases, bash history, git config) are stored in `mnt/local/` and are gitignored. These files persist across container restarts.

For details on available configuration options, see [mnt/local/README.md](mnt/local/README.md).

### Persisted Volumes

The following configurations are stored in Docker volumes and persist across container restarts:

- **`.kube`** - Kubernetes configuration (kubectl contexts, credentials)
- **`.ssh`** - SSH keys and SSH configuration
- **`.config`** - Application configurations (nvim, etc.)
- **`ubuntu-home`** - The complete `/home/ubuntu`, including Codex and Claude Code authentication, configuration, and sessions

### Docker-out-of-Docker

The host's Docker socket (`/var/run/docker.sock`) is mounted into the container with `:ro`. This still grants full control of the host Docker daemon. Only run trusted code in this environment. This allows you to use Docker CLI inside the container to control the host's Docker daemon. Any containers you create from inside will run on the host, not inside this container.
