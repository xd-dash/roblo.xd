SHELL := /bin/bash
.DEFAULT_GOAL := help

NIX_XD_ROOT ?= ../nix.xd
PROVIDER ?= podman
SCOPE ?= roblo-xd
FLAKE ?= $(CURDIR)
TARGET ?=#packages.$(shell nix eval --raw --expr builtins.currentSystem).container
IMAGE ?= localhost/roblo.xd-dev:arm64
PORT ?= 34872

.PHONY: help image image-load run stop clean

help:
	@printf '%s\n' \
	  'make image       Build the immutable Roblox toolchain through nix.xd' \
	  'make image-load  Load the resulting image into Podman' \
	  'make run         Mount this project and run the toolchain container' \
	  'make stop        Stop the development container'

image:
	@$(MAKE) -C "$(NIX_XD_ROOT)" build PROVIDER="$(PROVIDER)" SCOPE="$(SCOPE)" FLAKE="$(FLAKE)" TARGET="$(TARGET)"

image-load:
	@$(MAKE) -C "$(NIX_XD_ROOT)" export PROVIDER="$(PROVIDER)" SCOPE="$(SCOPE)" FLAKE="$(FLAKE)" TARGET="$(TARGET)" IMAGE="$(IMAGE)"

run:
	@podman run --rm -it --name "$(SCOPE)" -p "$(PORT):$(PORT)" -v "$(CURDIR):/workspace:Z" "$(IMAGE)" bash

stop:
	@podman stop "$(SCOPE)" 2>/dev/null || true

clean:
	@podman rm -f "$(SCOPE)" 2>/dev/null || true
