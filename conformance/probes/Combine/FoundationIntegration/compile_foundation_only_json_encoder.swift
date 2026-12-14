// SPDX-License-Identifier: Apache-2.0
// Spec memo M2.
import Foundation
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_compile_foundation_only_json_encoder(_ r: Recorder) {
    func check() {
        let encoder: any TopLevelEncoder = JSONEncoder()
        _ = encoder
    }
    _ = check
    r.record("compiles", true)
}
