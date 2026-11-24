// SPDX-License-Identifier: Apache-2.0
// Self-check of the Linux probe runner: a probe that reaches an unimplemented API.
import NashiRuntime
import ProbeKit

func probe_ProbeKitSelfTest_Host_trap(_ r: Recorder) {
    r.record("before", true)
    nashiUnimplemented("ProbeKitSelfTest.trap(_:with:)")
}
