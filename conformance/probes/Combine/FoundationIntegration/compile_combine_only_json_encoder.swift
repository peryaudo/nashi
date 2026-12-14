// SPDX-License-Identifier: Apache-2.0
// Spec memo M2.
import Foundation
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_compile_combine_only_json_encoder(_ r: Recorder) {
    func check() {
        func checkEncoder<E: TopLevelEncoder>(_ encoder: E.Type) where E.Output == Data {}
        checkEncoder(JSONEncoder.self)
    }
    _ = check
    r.record("compiles", true)
}
