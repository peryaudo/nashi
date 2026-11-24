# SPDX-License-Identifier: Apache-2.0
# Entry points for the judges (PROMPT.md §4.1). Builds go through the build daemon only.
.PHONY: build test check lint conform preflight

build:
	harness/build-request

# The suites named here must be seen passing in the build log: a test target that dropped out of
# Package.swift would otherwise go unnoticed, as ProbeKit's did.
TEST_SUITES = UnimplementedTests JSONValueTests ProbeRunLoopTests RecorderTests RegistryTests SnapshotTests VirtualClockTests HostPlanTests HostRunTests

test:
	@out=$$(harness/build-request --test); status=$$?; printf '%s\n' "$$out"; [ $$status -eq 0 ] || exit $$status; \
	log=$$(printf '%s\n' "$$out" | sed -n 's/^build-request: ok (.*; log \(.*\))$$/\1/p'); \
	[ -f "$$log" ] || { echo "make test: build-request named no log to check"; exit 1; }; \
	for suite in $(TEST_SUITES); do \
		grep -q "^Test Suite '$$suite' passed" "$$log" || { echo "make test: $$log does not show the suite $$suite passing"; exit 1; }; \
	done

lint:
	tools/claudemd-check
	tools/lint-integrity
	tools/license-check
	tools/hook-test
	tools/gen-registry --self-test
	tools/gen-registry --check
	tools/usage-log --verify
	tools/readme-check
	python3 harness/tests/test_merge_request.py
	python3 harness/tests/test_workflow_merge.py
	python3 oracle/OracleHost/pytests/test_run.py
	@for f in tools/* harness/* .claude/hooks/*; do \
		[ -f "$$f" ] || continue; \
		if head -1 "$$f" | grep -q '^#!' && [ ! -x "$$f" ]; then echo "lint: $$f has a shebang but is not executable"; exit 1; fi; \
		case "$$(head -1 "$$f")" in \
			*python3*) python3 -m py_compile "$$f" || exit 1 ;; \
			*bash*) bash -n "$$f" || exit 1 ;; \
		esac; \
	done; bash -n harness/env.sh

# `make check` is the gate of the merge queue. From M1 on it also runs the pass-count ratchet
# (tools/conform --ratchet) once the comparator exists.
check: lint test
	@if [ -x tools/conform ]; then tools/conform --ratchet; fi
	@echo "make check: ok"

conform:
	@if [ ! -x tools/conform ]; then echo "make conform: the comparator (tools/conform) is built in M1" >&2; exit 1; fi
	tools/conform $(if $(FILTER),--filter $(FILTER)) $(if $(HOLDOUT),--holdout)

preflight:
	tools/preflight
