# SPDX-License-Identifier: Apache-2.0
# Entry points. Everything runs directly in this worktree; any number of worktrees may run at once.
.PHONY: build test check conform setup
export PATH := $(shell . harness/env.sh && printf %s "$$PATH")

# The package, the modules for the Nashi target, ProbeKit with its host, the staged probes.
build:
	tools/build

test:
	tools/build --test

# What a change must pass before it lands: build, unit tests, lints, and the public and holdout
# probes of the modules it affects (tools/check says how). FULL=1 also runs every tool's self-tests.
check:
	tools/check

conform:
	tools/conform $(if $(FILTER),--filter $(FILTER)) $(if $(HOLDOUT),--holdout)

# Checks what ./dev needs and installs the git hook and the merge driver; prints what is missing.
setup:
	tools/setup
