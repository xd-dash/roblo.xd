SHELL := bash
IMAGE ?= roblox-dev
.PHONY: image up down check fmt lint ci
image:
	 podman build -t $(IMAGE) -f Containerfile .
up:
	 podman compose up --build
down:
	 podman compose down
check:
	 podman run --rm -v "$$PWD:/workspace:Z" -w /workspace $(IMAGE) bash -lc 'rokit install && wally install && rojo build default.project.json >/dev/null'
fmt:
	 podman run --rm -v "$$PWD:/workspace:Z" -w /workspace $(IMAGE) bash -lc 'rokit install && stylua src'
lint:
	 podman run --rm -v "$$PWD:/workspace:Z" -w /workspace $(IMAGE) bash -lc 'rokit install && selene src'
ci: check lint
