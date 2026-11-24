// SPDX-License-Identifier: Apache-2.0
// Self-check of the Linux probe runner: a probe that never returns.
import Foundation
import ProbeKit

func probe_ProbeKitSelfTest_Host_timeout(_ r: Recorder) {
    r.record("before", true)
    while true {
        Thread.sleep(forTimeInterval: 0.01)
    }
}
