SHELL := /bin/bash
.DEFAULT_GOAL := help

NIX ?= nix
NIX_XD_ROOT ?= ../nix.xd
ROJO_PORT ?= 34872
ROJO_ADDRESS ?= 0.0.0.0
PROJECT ?= default.project.json
IMAGE ?= localhost/roblo.xd-dev:arm64

.PHONY: help shell show check build rokit-install wally-install serve image up down fmt lint ci nix-xd

help:
	@printf '%s\n' \
	  'make shell          Enter the pinned Nix development shell' \
	  'make show           Evaluate the flake' \
	  'make check         Run Nix checks and project validation' \
	  'make build         Build the flake toolchain output' \
	  'make rokit-install Install project tools from rokit.toml' \
	  'make wally-install Install Roblox packages' \
	  'make serve         Serve the Rojo project for Studio' \
	  'make image         Build the development container' \
	  'make up|down       Start or stop the containerized toolchain' \
	  'make fmt|lint|ci   Format, lint, and run CI' \
	  'make nix-xd        Run through nix.xd Nix-Alpine orchestration'

shell:
	@$(NIX) develop

show:
	@$(NIX) flake show

check:
	@$(NIX) flake check
	@$(NIX) develop -c bash -c 'test -f "$(PROJECT)" && test -f rokit.toml && test -f wally.toml'

build:
	@$(NIX) build .#toolchain

rokit-install:
	@$(NIX) develop -c bash -c 'command -v rokit >/dev/null || curl -sSf https://raw.githubusercontent.com/rojo-rbx/rokit/main/scripts/install.sh | bash; rokit install'

wally-install:
	@$(NIX) develop -c bash -c 'command -v wally >/dev/null || rokit install; wally install'

serve:
	@$(NIX) develop -c bash -c 'rokit install && wally install && rojo serve "$(PROJECT)" --address "$(ROJO_ADDRESS)" --port "$(ROJO_PORT)"'

image:
	@podman build --platform linux/arm64 -t "$(IMAGE)" .

up:
	@podman run --rm -it --name roblo.xd -p "$(ROJO_PORT):$(ROJO_PORT)" -v "$$(pwd):/workspace:Z" "$(IMAGE)"

down:
	@podman stop roblo.xd 2>/dev/null || true

fmt:
	@$(NIX) develop -c stylua src

lint:
	@$(NIX) develop -c bash -c 'selene src'

ci: check fmt lint

nix-xd:
	@$(MAKE) -C "$(NIX_XD_ROOT)" run FLAKE="$$(pwd)" TARGET='#checks.$$(nix eval --raw --expr builtins.currentSystem).flake'
