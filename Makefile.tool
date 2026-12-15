# -*- makefile-gmake -*-
# Licensed under the MIT License
# https://github.com/craigahobbs/python-build/blob/main/LICENSE

.DEFAULT_GOAL := help

# Sync parallel build output by target (requires GNU Make 4.0+)
ifneq ($(filter output-sync,$(.FEATURES)),)
MAKEFLAGS += --output-sync=target
endif


# Python image
PYTHON_IMAGE ?= python:3
ifneq '$(USE_DOCKER)' ''
PYTHON_RUN := docker run -i --rm -u `id -u`:`id -g` -v $$HOME:$$HOME -v `pwd`:`pwd` -w `pwd` -e HOME=$$HOME$(if $(DOCKER_ENV), $(DOCKER_ENV)) $(PYTHON_IMAGE)
else ifneq '$(USE_PODMAN)' ''
PYTHON_RUN := podman run -i --rm -v $$HOME:$$HOME -v `pwd`:`pwd` -w `pwd` -e HOME=$$HOME$(if $(DOCKER_ENV), $(DOCKER_ENV)) $(PYTHON_IMAGE)
endif

# Python pip option
PIP_ARGS ?= -q --disable-pip-version-check
PIP_INSTALL_ARGS ?= --progress-bar off --no-compile

# The minimum age, in days, of an installed package release (empty to install the latest), and the requirements that
# are exempt from it - they are installed first, without their dependencies. pip 26.1 or later applies it; an older
# pip installs the latest.
RELEASE_AGE ?= 7
RELEASE_AGE_EXCLUDE ?=
PIP_RELEASE_AGE = $(if $(RELEASE_AGE),env PIP_UPLOADED_PRIOR_TO=P$(RELEASE_AGE)D PIP_ONLY_FINAL=:all: )

# Python virtual environment
DEFAULT_VENV_DIR := build/env
DEFAULT_VENV_BIN := $(strip $(PYTHON_RUN) $(DEFAULT_VENV_DIR)/bin)
DEFAULT_VENV_PYTHON := $(strip $(PYTHON_RUN) $(DEFAULT_VENV_DIR)/bin/python3)
DEFAULT_VENV_BUILD := $(DEFAULT_VENV_DIR).build
ifeq '$(USE_DOCKER)$(USE_PODMAN)' ''
ifeq '$(OS)' 'Windows_NT'
ifeq ($(shell python3 -c "import sysconfig; print(sysconfig.get_preferred_scheme('user'))"),nt_user)
DEFAULT_VENV_BIN := $(strip $(PYTHON_RUN) $(DEFAULT_VENV_DIR)/Scripts)
DEFAULT_VENV_PYTHON := $(strip $(PYTHON_RUN) $(DEFAULT_VENV_DIR)/Scripts/python.exe)
endif
endif
endif


.PHONY: _help help
help: _help
_help:
	@echo "usage: make [clean|commit|gh-pages|lint|test|superclean]"


.PHONY: _clean clean
clean: _clean
_clean:
	rm -rf build/


.PHONY: _superclean superclean
superclean: clean _superclean
_superclean:
ifneq '$(USE_DOCKER)' ''
	-docker rmi -f $(PYTHON_IMAGE)
else ifneq '$(USE_PODMAN)' ''
	-podman rmi -f $(PYTHON_IMAGE)
endif


.PHONY: commit
commit: test lint


.PHONY: test
test:


.PHONY: lint
lint:


.PHONY: gh-pages
gh-pages:


$(DEFAULT_VENV_BUILD):
	$(PYTHON_RUN) python3 -m venv --without-pip $(DEFAULT_VENV_DIR)
	$(if $(and $(RELEASE_AGE),$(RELEASE_AGE_EXCLUDE)),$(PYTHON_RUN) python3 -m pip --python $(DEFAULT_VENV_DIR) $(PIP_ARGS) install $(PIP_INSTALL_ARGS) --no-deps $(RELEASE_AGE_EXCLUDE))
	$(PYTHON_RUN) $(PIP_RELEASE_AGE)python3 -m pip --python $(DEFAULT_VENV_DIR) $(PIP_ARGS) install $(PIP_INSTALL_ARGS) $(TESTS_REQUIRE)
	touch $@
