SHELL := /bin/bash
.DEFAULT_GOAL := help

IMAGE ?= localhost/roblo.xd-dev:arm64
CONTAINER ?= roblo-xd
PORT ?= 34872
PROJECT ?= default.project.json\nLOG_DIR ?= $(HOME)/.logs/nix.xd

.PHONY: help build run shell serve stop clean

help:
	@printf '%s\n' \
	  'make build   Build the immutable toolchain image' \
	  'make run     Mount this checkout and open the container shell' \
	  'make shell   Open a shell with the checkout mounted' \
	  'make serve   Mount the checkout and serve it through Rojo' \
	  'make stop    Stop the development container'

build:
	@podman build --platform linux/arm64 -t "$(IMAGE)" -f Containerfile .

run shell:
	@podman run --rm -it --name "$(CONTAINER)" \
	  -p "$(PORT):$(PORT)" \
	  -v "$(CURDIR):/workspace:Z" \
	  "$(IMAGE)" bash

serve:
	@podman run --rm -it --name "$(CONTAINER)" \
	  -p "$(PORT):$(PORT)" \
	  -v "$(CURDIR):/workspace:Z" \
	  "$(IMAGE)" \
	  bash -lc 'wally install && rojo serve "$(PROJECT)" --address 0.0.0.0 --port "$(PORT)"'

stop:
	@podman stop "$(CONTAINER)" 2>/dev/null || true

clean:
	@podman rm -f "$(CONTAINER)" 2>/dev/null || true
