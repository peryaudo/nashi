// SPDX-License-Identifier: Apache-2.0
// Spec memo M1.
import Combine
import Dispatch
import ProbeKit

func probe_Combine_FoundationIntegration_compile_combine_only_dispatch(_ r: Recorder) {
    func check<S: Scheduler>(_ scheduler: S) {}
    check(DispatchQueue.main)
    r.record("compiles", true)
}
