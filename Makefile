SHELL := /bin/bash
.DEFAULT_GOAL := help

.PHONY: help validate test check package build-rootfs build-iso qemu-test clean

help:
	@printf '%s\n' \
	  'Distribution development targets:' \
	  '  make validate     Validate pinned Trisquel build configuration' \
	  '  make test         Run fail-closed configuration tests' \
	  '  make check        Check rootfs bootstrap prerequisites' \
	  '  make package      Build the project desktop Debian package' \
	  '  make build-rootfs Build a minimal Trisquel Ecne root filesystem' \
	  '  make build-iso    Build a bootable Trisquel Mini-based prototype ISO' \
	  '  make qemu-test    Boot the ISO in QEMU and capture a screenshot' \
	  '  make clean        Remove generated build output'

validate:
	@bash ./scripts/validate-config.sh

test: validate
	@bash ./scripts/test-config.sh

check: validate
	@bash ./scripts/check-prerequisites.sh

package: validate
	@bash ./scripts/build-desktop-package.sh

build-rootfs: check
	@bash ./scripts/build-rootfs.sh

build-iso: package
	@sudo bash ./scripts/build-live-iso.sh

qemu-test:
	@sudo bash ./scripts/qemu-smoke-test.sh

clean:
	@if [[ -d build ]]; then \
	  printf 'Removing build/\n'; \
	  rm -rf -- build; \
	else \
	  printf 'Nothing to clean.\n'; \
	fi
