SHELL := /bin/bash
.DEFAULT_GOAL := help

.PHONY: help validate test check build-rootfs clean

help:
	@printf '%s\n' \
	  'Distribution development targets:' \
	  '  make validate   Validate pinned build configuration and package list' \
	  '  make test       Run fail-closed configuration tests' \
	  '  make check      Check local build prerequisites' \
	  '  make build-rootfs Build a minimal Trisquel Ecne root filesystem' \
	  '  make clean      Remove the generated build directory'

validate:
	@bash ./scripts/validate-config.sh

test: validate
	@bash ./scripts/test-config.sh

check: validate
	@bash ./scripts/check-prerequisites.sh

build-rootfs: check
	@bash ./scripts/build-rootfs.sh

clean:
	@if [[ -d build ]]; then \
	  printf 'Removing build/\n'; \
	  rm -rf -- build; \
	else \
	  printf 'Nothing to clean.\n'; \
	fi
