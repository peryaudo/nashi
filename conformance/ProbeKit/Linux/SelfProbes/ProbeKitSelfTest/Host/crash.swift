// SPDX-License-Identifier: Apache-2.0
// Self-check of the Linux probe runner: a probe that ends the host.
import ProbeKit

func probe_ProbeKitSelfTest_Host_crash(_ r: Recorder) {
    r.record("before", true)
    fatalError("ProbeKitSelfTest: this probe ends the host")
}
