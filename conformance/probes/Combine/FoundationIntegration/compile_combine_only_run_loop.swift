// SPDX-License-Identifier: Apache-2.0
// Spec memo M2.
import Foundation
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_compile_combine_only_run_loop(_ r: Recorder) {
    func check() {
        _ = RunLoop.main.minimumTolerance
    }
    _ = check
    r.record("compiles", true)
}
