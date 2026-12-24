# Dev Container

A ready-made [dev container](https://containers.dev) for working on the bot, so everyone gets the same tools.

## Local Quick Start

With [DevPod](https://devpod.sh) installed, run this from the repo root:

```sh
devpod up .              # create and start the container
devpod up . --recreate   # rebuild it after changing anything in this folder
```

`npm install` runs automatically the first time.

## Kubernetes With DevPod

The devcontainer can run as a DevPod workspace in Kubernetes. This configuration
does not use Docker named volumes or Docker-specific security arguments, so the
workspace is intentionally disposable until persistent storage is added.

### Requirements

Install `kubectl` and [DevPod](https://devpod.sh), then make sure your kubeconfig
can access the cluster:

```sh
kubectl config current-context
kubectl get nodes
```

The cluster needs permission for DevPod to create and manage pods in the target
namespace. It also needs network access to GitHub, `ghcr.io`, GitHub releases,
and the npm registry because the image and dependencies are downloaded during
workspace creation.

### Configure the Kubernetes provider

Add and select the Kubernetes provider on each machine that will connect to the
workspace:

```sh
devpod provider add kubernetes
devpod provider use kubernetes
```

Use the provider's options to select the Kubernetes namespace and context if
they are not already supplied by your kubeconfig. A namespace can be created
with:

```sh
kubectl create namespace bootymuncher-dev
```

Check the available provider options with:

```sh
devpod provider options kubernetes
```

### Create the workspace

From a checkout of this repository, start the workspace with:

```sh
devpod up . --provider kubernetes
```

For a workspace created independently of the local checkout, use the repository
URL instead:

```sh
devpod up https://github.com/TalesNotTails/bootymuncher_bot.git \
  --provider kubernetes
```

For a private repository, configure Git credentials for DevPod rather than
putting credentials in the image or repository. DevPod builds the image from
`.devcontainer/Dockerfile` and runs `npm install` after the container starts.

### Connect from another machine

Install DevPod and configure access to the same cluster on the other machine.
Use the same workspace source and provider, then connect to the existing
workspace by its DevPod name:

```sh
devpod list
devpod ssh <workspace-name> --provider kubernetes
```

If the workspace was created from the repository URL, use that same URL when
running `devpod up` on the second machine so DevPod resolves the same workspace.
The exact workspace name can be found with `devpod list`.

To open the workspace with an editor instead of an SSH shell:

```sh
devpod up <workspace-name> --provider kubernetes --ide vscode
```

### Rebuild or remove the workspace

Rebuild after changing `.devcontainer/Dockerfile`, `devcontainer.json`, or the
Neovim configuration:

```sh
devpod up <workspace-name> --provider kubernetes --recreate
```

Remove the disposable workspace when finished:

```sh
devpod delete <workspace-name> --provider kubernetes
```

The current setup does not persist the workspace, npm packages, or OpenCode
configuration across deletion or recreation. Add Kubernetes-backed persistent
storage before relying on those files surviving workspace replacement.

## What you get

- **Node 25** on Debian trixie
- **Shell:** zsh with Oh My Zsh
- **Editor:** Neovim 0.11.5, preconfigured
- **Command line tools:** `git`, `curl`, `ripgrep`, `fd` (run it as `fdfind`), `unzip`, `build-essential`
- **npm tools:** `typescript`, `typescript-language-server`, `eslint_d`, `prettier`, `vscode-langservers-extracted`, `opencode`

## What's in this folder

| File                | What it controls                                         |
| ------------------- | -------------------------------------------------------- |
| `devcontainer.json` | How the container runs: user, shell, and setup steps |
| `Dockerfile`        | What gets installed in the image                         |
| `nvim/init.lua`     | Neovim settings, plugins, and shortcuts                  |

## Neovim shortcuts

The leader key is `Space`.

| Keys        | Action                                  |
| ----------- | --------------------------------------- |
| `Space /`   | Search text across the project          |
| `Space f f` | Find a file tracked by git              |
| `Space e`   | Show or hide the file tree (right side) |
| `Space h p` | Preview the git change under the cursor |
| `K`         | Show info about the symbol (hover)      |
| `g d`       | Go to definition                        |
| `Space k`   | Show the error or warning details       |
| `Space c a` | Code actions                            |
| `Space e f` | Fix all ESLint problems (also on save)  |

The color scheme is [kanagawa](https://github.com/rebelot/kanagawa.nvim). For another variant, change `theme` in `nvim/init.lua` to `dragon` or `lotus`.

The config is copied into the image when it's built, so rebuild after editing it.

## File Ownership

You work as the non-root `node` user, and `sudo` needs no password. UID
remapping is disabled because this configuration targets a Kubernetes-hosted
workspace rather than a local bind mount.

Keep `remoteUser` set to `node` so the development tools do not run as root.
The Kubernetes pod owns its workspace files, so local host ownership does not
apply.

The following local-container ownership commands are only relevant when using
the devcontainer with Docker or Podman, not with the Kubernetes provider:

```sh
# Rootless Podman (0:0 here means your own account)
podman unshare chown -R 0:0 .

# Docker
sudo chown -R "$(id -u):$(id -g)" .
```
