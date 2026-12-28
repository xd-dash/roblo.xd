SHELL := /bin/bash
.DEFAULT_GOAL := help

IMAGE ?= localhost/roblo.xd-dev:arm64
CONTAINER ?= roblo-xd
PORT ?= 34872
PROJECT ?= default.project.json
LOG_DIR ?= $(HOME)/.logs/nix.xd
LOG_CMD = LOG_DIR="$(LOG_DIR)" bash bin/roblo-xd-log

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

run:
	@$(LOG_CMD) roblo-run podman run --rm -it --name "$(CONTAINER)" \
	  -p "$(PORT):$(PORT)" \
	  -v "$(CURDIR):/workspace:Z" \
	  "$(IMAGE)" -l

shell:
	@$(LOG_CMD) roblo-shell podman run --rm -it --name "$(CONTAINER)" \
	  -v "$(CURDIR):/workspace:Z" \
	  "$(IMAGE)" -l

serve:
	@$(LOG_CMD) roblo-serve podman run --rm -it --name "$(CONTAINER)" \
	  -p "$(PORT):$(PORT)" \
	  -v "$(CURDIR):/workspace:Z" \
	  "$(IMAGE)" -lc 'wally install && rojo serve "$(PROJECT)" --address 0.0.0.0 --port "$(PORT)"'

fmt:
	@$(LOG_CMD) roblo-fmt podman run --rm -i -v "$(CURDIR):/workspace:Z" "$(IMAGE)" -lc 'stylua src'

lint:
	@$(LOG_CMD) roblo-lint podman run --rm -i -v "$(CURDIR):/workspace:Z" "$(IMAGE)" -lc 'selene src'

ci:
	@$(LOG_CMD) roblo-ci bash -c '$(MAKE) --no-print-directory lint'

stop:
	@$(LOG_CMD) roblo-stop podman stop "$(CONTAINER)"

clean:
	@$(LOG_CMD) roblo-clean podman rm -f "$(CONTAINER)"
