# SPDX-License-Identifier: Apache-2.0
# Entry points for the judges (PROMPT.md §4.1). Builds go through the build daemon only.
.PHONY: build test check lint conform preflight scope

# `make check` runs what the change can reach. tools/check-scope decides that from the paths in
# which the tree differs from main, and answers `full` on main itself, for a change of a judge,
# and for a path no rule covers; its docstring is the statement of the rules. `make check FULL=1`
# runs everything whatever the paths are, and so do `make lint` and `make test` by themselves.
# Nothing given to make narrows a run: the variables below are set here whatever the command line
# or the environment says.
# A step that is not reached is named on standard output, and stands as main's full run judged it.
ifeq ($(MAKECMDGOALS),check)
ifneq ($(FULL)$(NASHI_CHECK_FULL),)
override SCOPE := full
else
override SCOPE := $(shell tools/check-scope --make)
ifneq ($(.SHELLSTATUS),0)
$(error make check: tools/check-scope gave no scope (exit status $(.SHELLSTATUS)); nothing was judged)
endif
ifeq ($(filter full lint,$(firstword $(SCOPE))),)
$(error make check: tools/check-scope printed no scope; nothing was judged)
endif
ifneq ($(filter-out full lint harness toolchain apps swift conform=%,$(SCOPE)),)
$(error make check: tools/check-scope printed no scope; nothing was judged)
endif
endif
else
override SCOPE := full
endif
# A make that this one starts (the tests of the judges ask `make -n check` what it would run)
# is told that the run is full; the variable can widen a run and never narrows one.
ifneq ($(filter full,$(SCOPE)),)
override SCOPE := full
export NASHI_CHECK_FULL := 1
endif
# $(call reached,<group>) before a command: nothing when the group is reached, otherwise the words
# that turn the command into the line that names it as not run. `judges` is reached by `full` only.
# $(call apart,<group>) before a command that the group's own step runs too, among its tests, and
# that reads what any unit may change: it is run by itself exactly when the group is not reached.
override reached = $(if $(filter full $(1),$(SCOPE)),,@echo "make check: not reached by the change, judged on main:" )
override apart = $(if $(filter full $(1),$(SCOPE)),@echo "make check: run with the tests of the group $(1):" )
override CONFORM_MODULES := $(patsubst conform=%,%,$(filter conform=%,$(SCOPE)))
override RATCHET := $(if $(filter full conform=*,$(SCOPE)),tools/conform --ratchet,$(if $(CONFORM_MODULES),tools/conform --ratchet --modules $(CONFORM_MODULES)))

# A build is the package with the official toolchain and then every module of Sources/ for the
# Nashi target with Nashi's compilers (harness/build-daemon, PROMPT.md §6.3).
build:
	harness/build-request

# Says what the run of `make check` covers and why.
scope:
	@tools/check-scope $(if $(FULL),--full)

# The suites named here must be seen passing, each with at least one test, in the build log: a test
# target that dropped out of Package.swift would otherwise go unnoticed, as ProbeKit's did.
TEST_SUITES = UnimplementedTests JSONValueTests ProbeRunLoopTests RecorderTests RegistryTests SnapshotTests VirtualClockTests HostPlanTests HostRunTests \
	ApiUsageCollectorTests ApiUsageScanTests ApiUsagePinsTests ApiUsageCommandTests

test:
	$(call reached,swift)conformance/ProbeKit/check-suites $(TEST_SUITES)

# The steps of the lint but the loop over the scripts, in the Makefile's order. They are run at
# once by tools/check-scope --at-once, as many at a time as harness/limited gives CPUs, and
# printed whole in this order; the first that fails ends the recipe with its own output and
# status, as it would one after another, and an interrupt ends every one of them. None of them
# shares a directory, a port, a kept build, a daemon or a state file with another: the suites
# work in temporary directories of their own, with stand-ins for the daemons and the Mac, the
# lints only read the tree, and tools/api-usage/run is the one step that builds, and so the one
# user of the worktree's build daemon and of its .build.
override define LINT_STEPS
tools/claudemd-check
tools/lint-integrity
tools/license-check
$(call reached,judges)tools/hook-test
$(call reached,judges)tools/gen-registry --self-test
tools/gen-registry --check
tools/conform --target-areas
tools/clone-apps --self-test
tools/clone-apps --check
$(call reached,apps)tools/api-usage/run --check docs/api-usage.md
$(call reached,judges)conformance/ProbeKit/check-suites --self-test
tools/usage-log --verify
tools/readme-check
$(call apart,harness)python3 harness/tests/test_api_docs_merge.py
$(call apart,judges)python3 -B conformance/ProbeKit/Linux/test_runner.py Package
$(call reached,harness)python3 harness/tests/test_merge_request.py
$(call reached,harness)python3 harness/tests/test_workflow_merge.py
$(call reached,harness)python3 harness/tests/test_rulebook_refs.py
$(call reached,harness)python3 harness/tests/test_check_scope.py
$(call reached,judges)python3 oracle/OracleHost/pytests/test_run.py
$(call reached,toolchain)python3 toolchain/tests/test_fetch.py
$(call reached,toolchain)python3 toolchain/tests/test_build.py
$(call reached,toolchain)python3 toolchain/acceptance/runner-tests/test_run.py
endef
override define newline


endef
# NASHI_CHECK_SERIAL=1, on the command line or in the environment, runs the steps one after another
# as lines of the recipe, those below, which harness/tests/test_check_scope.py holds to LINT_STEPS
# under every scope; it changes nothing of what is run. `make -n` prints those lines too: what make
# prints is then what each step runs, and the tests of the judges read it so.
override SERIAL := $(if $(NASHI_CHECK_SERIAL)$(findstring n,$(firstword -$(MAKEFLAGS))),serial)

# The loop over the scripts stays serial, after the steps: it compiles every script of tools/,
# harness/ and .claude/hooks/ into the __pycache__ directories beside them, from which the suites
# load those scripts.
lint:
ifeq ($(SERIAL),serial)
	tools/claudemd-check
	tools/lint-integrity
	tools/license-check
	$(call reached,judges)tools/hook-test
	$(call reached,judges)tools/gen-registry --self-test
	tools/gen-registry --check
	tools/conform --target-areas
	tools/clone-apps --self-test
	tools/clone-apps --check
	$(call reached,apps)tools/api-usage/run --check docs/api-usage.md
	$(call reached,judges)conformance/ProbeKit/check-suites --self-test
	tools/usage-log --verify
	tools/readme-check
	$(call apart,harness)python3 harness/tests/test_api_docs_merge.py
	$(call apart,judges)python3 -B conformance/ProbeKit/Linux/test_runner.py Package
	$(call reached,harness)python3 harness/tests/test_merge_request.py
	$(call reached,harness)python3 harness/tests/test_workflow_merge.py
	$(call reached,harness)python3 harness/tests/test_rulebook_refs.py
	$(call reached,harness)python3 harness/tests/test_check_scope.py
ifeq ($(SCOPE),full)
	python3 oracle/OracleHost/pytests/test_run.py
else
	$(call reached,judges)python3 oracle/OracleHost/pytests/test_run.py
endif
	$(call reached,toolchain)python3 toolchain/tests/test_fetch.py
	$(call reached,toolchain)python3 toolchain/tests/test_build.py
	$(call reached,toolchain)python3 toolchain/acceptance/runner-tests/test_run.py
else
	@tools/check-scope --at-once '$(subst $(newline),' ',$(LINT_STEPS))'
endif
	@for f in tools/* harness/* .claude/hooks/*; do \
		[ -f "$$f" ] || continue; \
		if head -1 "$$f" | grep -q '^#!' && [ ! -x "$$f" ]; then echo "lint: $$f has a shebang but is not executable"; exit 1; fi; \
		case "$$(head -1 "$$f")" in \
			*python3*) python3 -m py_compile "$$f" || exit 1 ;; \
			*bash*) bash -n "$$f" || exit 1 ;; \
		esac; \
	done; bash -n harness/env.sh

# `make check` is the gate of the merge queue. From M1 on it also runs the pass-count ratchet
# (tools/conform --ratchet) once the comparator exists. That one command is the only step that
# builds and runs the probes of the tree, and it does so once: its own tests use stand-ins.
# In a full run the same command, after the judges' own tests, runs the tests of the differential
# fuzzers' machinery (fuzz/minimize/tests) and the self-check of each fuzzer (PROMPT.md §7.7),
# which builds its generator and interpreter and holds them to fuzz/<Module>/check.py.
# With --modules it still runs and ratchets every probe and verifies the judges; only the
# comparator's own tests, which a change that is given modules cannot reach, are left to main.
check: scope lint test
	@if [ -x tools/conform ]; then $(or $(RATCHET),echo "make check: no probe is reached by the change; the ratchet stands as judged on main"); fi
	@echo "make check: ok (scope: $(SCOPE))"

conform:
	@if [ ! -x tools/conform ]; then echo "make conform: the comparator (tools/conform) is built in M1" >&2; exit 1; fi
	tools/conform $(if $(FILTER),--filter $(FILTER)) $(if $(HOLDOUT),--holdout)

preflight:
	tools/preflight
