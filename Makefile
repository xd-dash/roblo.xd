SHELL := /bin/bash
.DEFAULT_GOAL := help
IMAGE ?= localhost/roblo.xd-dev:arm64
CONTAINER ?= roblo-xd
PORT ?= 34872
WORKSPACE_DIR ?= $(abspath $(CURDIR)/../workspace)
PROJECT_DIR ?= $(WORKSPACE_DIR)
PROJECT ?= default.project.json
REPO_URL ?=
REPO_NAME ?=
LOG_DIR ?= $(HOME)/.logs/nix.xd
LOG_CMD = LOG_DIR="$(LOG_DIR)" bash bin/roblo-xd-log
.PHONY: help sync-repo sync-prep run shell serve fmt lint ci stop clean
help:
	@printf '%s\n' \
	  'make run       Open the Nix-built Rokit toolchain image with this checkout mounted' \
	  'make shell     Open an interactive project shell' \
	  'make serve     Install project tools from rokit.toml and serve through Rojo' \
	  'make fmt       Format Luau source with StyLua' \
	  'make lint      Lint Luau source with Selene' \
	  'make ci        Run project checks' \
	  'make stop      Stop the development container'
sync-repo:
	@test -n "$(REPO_URL)" || { echo 'REPO_URL is required' >&2; exit 2; }
	@mkdir -p "$(WORKSPACE_DIR)"
	@name="$(REPO_NAME)"; \\
	  if [ -z "$name" ]; then name="$(basename -s .git "$(REPO_URL)")"; fi; \\
	  target="$(WORKSPACE_DIR)/$name"; \\
	  if [ -e "$target/.git" ]; then git -C "$target" pull --ff-only; \\
	  elif [ -e "$target" ]; then echo "Refusing to clone over existing non-Git directory: $target"; exit 1; \\
	  else git clone "$(REPO_URL)" "$target"; fi; \\
	  echo "Repository workspace: $target"

sync-prep:
	@test -d "$(PROJECT_DIR)" || { echo "PROJECT_DIR does not exist: $(PROJECT_DIR)" >&2; exit 2; }
	@mkdir -p "$(PROJECT_DIR)/src/ServerScriptService" "$(PROJECT_DIR)/src/ReplicatedStorage" "$(PROJECT_DIR)/src/ServerStorage" "$(PROJECT_DIR)/src/StarterPlayer/StarterPlayerScripts" "$(PROJECT_DIR)/src/StarterPlayer/StarterCharacterScripts" "$(PROJECT_DIR)/src/StarterGui"
	@printf '%s\\n' 'Prepared Script Sync directories for:' '$(PROJECT_DIR)' '' 'Use these host directories in Roblox Studio:' '$(PROJECT_DIR)/src/ServerScriptService' '$(PROJECT_DIR)/src/ReplicatedStorage' '$(PROJECT_DIR)/src/ServerStorage' '$(PROJECT_DIR)/src/StarterPlayer/StarterPlayerScripts' '$(PROJECT_DIR)/src/StarterPlayer/StarterCharacterScripts' '$(PROJECT_DIR)/src/StarterGui'
run:
	@$(LOG_CMD) roblo-run podman run --rm -it --name "$(CONTAINER)" -p "127.0.0.1:$(PORT):$(PORT)" -v "$(PROJECT_DIR):/workspace:Z" "$(IMAGE)" -l
shell:
	@$(LOG_CMD) roblo-shell podman run --rm -it --name "$(CONTAINER)" -v "$(CURDIR):/workspace:Z" "$(IMAGE)" -l
serve:
	@$(LOG_CMD) roblo-serve podman run --rm -it --name "$(CONTAINER)" -p "127.0.0.1:$(PORT):$(PORT)" -v "$(CURDIR):/workspace:Z" "$(IMAGE)" -lc 'rojo serve "$(PROJECT)" --address 0.0.0.0 --port "$(PORT)"'
fmt:
	@$(LOG_CMD) roblo-fmt podman run --rm -i -v "$(CURDIR):/workspace:Z" "$(IMAGE)" -lc 'stylua src'
lint:
	@$(LOG_CMD) roblo-lint podman run --rm -i -v "$(CURDIR):/workspace:Z" "$(IMAGE)" -lc 'selene src'
ci:
	@$(MAKE) --no-print-directory lint PROJECT_DIR="$(PROJECT_DIR)"
stop:
	@$(LOG_CMD) roblo-stop podman stop "$(CONTAINER)"
clean:
	@$(LOG_CMD) roblo-clean podman rm -f "$(CONTAINER)"
