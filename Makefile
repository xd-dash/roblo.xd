SHELL := /bin/bash
.DEFAULT_GOAL := help

IMAGE ?= localhost/roblo.xd-dev:arm64
CONTAINER ?= roblo-xd
PORT ?= 34872
PROJECT ?= default.project.json
LOG_DIR ?= $(HOME)/.logs/nix.xd

.PHONY: help run shell serve fmt lint ci stop clean

help:
	@printf '%s\n' \
	  'make run       Open the Nix-built toolchain image with this checkout mounted' \
	  'make shell     Open an interactive project shell' \
	  'make serve     Install Wally packages and serve through Rojo' \
	  'make fmt       Format Luau source with StyLua' \
	  'make lint      Lint Luau source with Selene' \
	  'make ci        Run project checks' \
	  'make stop      Stop the development container'

run shell:
	@podman run --rm -it --name "$(CONTAINER)" \
	  -p "$(PORT):$(PORT)" \
	  -v "$(CURDIR):/workspace:Z" \
	  "$(IMAGE)" -l

serve:
	@mkdir -p "$(LOG_DIR)"
	@stamp="$$(date -u +%Y%m%dT%H%M%SZ)"; \
	 log="$(LOG_DIR)/roblo-serve-$$stamp.log"; \
	 set -o pipefail; \
	 podman run --rm -it --name "$(CONTAINER)" \
	   -p "$(PORT):$(PORT)" \
	   -v "$(CURDIR):/workspace:Z" \
	   "$(IMAGE)" -lc 'wally install && rojo serve "$(PROJECT)" --address 0.0.0.0 --port "$(PORT)"' \
	   2>&1 | tee "$$log"; \
	 status=$$?; echo "Log: $$log"; exit $$status

fmt:
	@podman run --rm -i -v "$(CURDIR):/workspace:Z" "$(IMAGE)" -lc 'stylua src'

lint:
	@podman run --rm -i -v "$(CURDIR):/workspace:Z" "$(IMAGE)" -lc 'selene src'

ci: lint

stop:
	@podman stop "$(CONTAINER)" 2>/dev/null || true

clean:
	@podman rm -f "$(CONTAINER)" 2>/dev/null || true
