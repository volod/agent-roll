# Entry points of agent-roll. Targets live in make/*.mk, grouped by their `##@` sections.
SHELL := /bin/bash
PROJECT_ROOT := $(patsubst %/,%,$(dir $(abspath $(lastword $(MAKEFILE_LIST)))))

.DEFAULT_GOAL := help

# Owner helpers come first: in their argument mode (HUMAN_MODE) no other target may exist.
include $(PROJECT_ROOT)/make/human.mk
ifeq ($(HUMAN_MODE),)
include $(PROJECT_ROOT)/make/agents.mk
include $(PROJECT_ROOT)/make/checks.mk

##@ General
.PHONY: help
help: ## List available targets
	@awk -f "$(PROJECT_ROOT)/make/help.awk" $(MAKEFILE_LIST)
endif
