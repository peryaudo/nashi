// SPDX-License-Identifier: Apache-2.0
// Spec memo M2.
import Foundation
import ProbeKit

func probe_Combine_FoundationIntegration_compile_foundation_only_json_encoder(_ r: Recorder) {
    func check() {
        func checkEncoder<E: TopLevelEncoder>(_ encoder: E.Type) {}
        checkEncoder(JSONEncoder.self)
    }
    _ = check
    r.record("compiles", true)
}
