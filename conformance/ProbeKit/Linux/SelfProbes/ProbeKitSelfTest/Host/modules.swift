// SPDX-License-Identifier: Apache-2.0
// Self-check of the Linux probe runner: a probe can import the framework modules of the package.
import Combine
import ProbeKit

func probe_ProbeKitSelfTest_Host_modules(_ r: Recorder) {
    r.record("imported", ["Combine"])
}
