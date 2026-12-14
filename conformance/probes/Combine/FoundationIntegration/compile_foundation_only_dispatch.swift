// SPDX-License-Identifier: Apache-2.0
// Spec memo M1.
import Foundation
import ProbeKit

func probe_Combine_FoundationIntegration_compile_foundation_only_dispatch(_ r: Recorder) {
    func check() { _ = DispatchQueue.main.minimumTolerance }
    _ = check
    r.record("compiles", true)
}
