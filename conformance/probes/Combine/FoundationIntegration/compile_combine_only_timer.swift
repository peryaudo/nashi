// SPDX-License-Identifier: Apache-2.0
// Spec memo M2.
import Foundation
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_compile_combine_only_timer(_ r: Recorder) {
    func check() {
        _ = Timer.publish(every: 1, on: .main, in: .default)
    }
    _ = check
    r.record("compiles", true)
}
