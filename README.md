# Portable Roblox development environment

`roblo.xd` is a general-purpose, containerized Roblox toolchain. It does not contain a particular game's source code. Game repositories live in a separate workspace directory and are mounted into the toolchain when a command runs.

From this repository, clone or update a game repository into the workspace:

```bash
make sync-repo REPO_URL=https://github.com/example/my-game.git
```

The default workspace is the sibling directory `../workspace`. Override it with `WORKSPACE_DIR=/absolute/path` when needed. `sync-repo` fast-forwards an existing checkout and refuses to overwrite a non-Git directory.

Prepare host directories for importing an existing Team Create place with Roblox Studio Script Sync:

```bash
make sync-prep PROJECT_DIR="$HOME/workspace/my-game"
```

In Studio, choose the printed host paths with **Script Sync → Sync with Directory…** and keep the Studio copy for the initial import. Studio remains the source of truth for Team Create assets; the game repository owns scripts and project configuration.

Run the containerized Rojo server against the external project:

```bash
make serve PROJECT_DIR="$HOME/workspace/my-game"
```

The project is mounted at `/workspace` inside the temporary container. The container is disposable; the source files persist in the external repository.
