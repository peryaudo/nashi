<!-- SPDX-License-Identifier: Apache-2.0 -->
# Combine/FoundationIntegration

The target run of `make conform FILTER=Combine` reported 177/180 PASS for
this already-listed area. Three public probes fail to compile:

- `run_loop_dated_common_mode`
- `run_loop_immediate_common_mode`
- `run_loop_repeating_common_mode`

All three import CoreFoundation to register a custom common mode through
`CFRunLoopAddCommonMode`. The Nashi target lacks CoreFoundation and Foundation's
public RunLoop API has no equivalent for registering a custom common mode.
The probes await that module and API. None appears in `conformance/PASSING.txt`.
