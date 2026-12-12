SHELL := /bin/bash
.DEFAULT_GOAL := help

.PHONY: help check build-rootfs clean

help:
	@printf '%s\n' \
	  'Distribution development targets:' \
	  '  make check       Check local build prerequisites' \
	  '  make build-rootfs Build a minimal Trisquel Ecne root filesystem' \
	  '  make clean       Remove the generated build directory'

check:
	@./scripts/check-prerequisites.sh

build-rootfs:
	@./scripts/build-rootfs.sh

clean:
	@if [[ -d build ]]; then \
	  printf 'Removing build/\n'; \
	  rm -rf -- build; \
	else \
	  printf 'Nothing to clean.\n'; \
	fi
