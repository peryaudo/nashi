// SPDX-License-Identifier: Apache-2.0
// Self-check of the Linux probe runner: a probe that runs to its end.
import ProbeKit

func probe_ProbeKitSelfTest_Host_ok(_ r: Recorder) {
    r.record("values", [1, 2, 3].map { $0 * 2 })
    r.record("sum", 0.1 + 0.2)
    r.record("text", "nashi")
}
