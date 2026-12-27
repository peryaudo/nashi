# SPDX-License-Identifier: Apache-2.0
# Entry points. Everything runs directly in this worktree; any number of worktrees may run at once.
.PHONY: build test check check-records check-resolved conform setup

# The package, the modules for the Nashi target, ProbeKit with its host, the staged probes.
build:
	. harness/env.sh && exec tools/build

# ONLY=<name>[,<name>...] runs those tests alone, which is no whole run (tools/build says which names).
# Only the command line gives ONLY, so that one left in the environment narrows nothing.
test:
	. harness/env.sh && exec tools/build --test $(if $(findstring command line,$(origin ONLY)),--only "$$ONLY")

# What a change must pass before it lands: build, unit tests, lints, and the public and holdout
# probes of the modules it affects (tools/check says how). FULL=1 also runs every tool's self-tests.
check:
	. harness/env.sh && exec tools/check

# The checks of them that read a record file; harness/land runs these alone where a passed check still
# stands (harness/land-result.md).
check-records:
	. harness/env.sh && exec tools/check --records

check-resolved:
	. harness/env.sh && exec tools/check --resolved

conform:
	. harness/env.sh && exec tools/conform $(if $(FILTER),--filter $(FILTER)) $(if $(HOLDOUT),--holdout)

# Checks what ./dev needs and installs the git hook and the merge driver; prints what is missing.
setup:
	tools/setup
