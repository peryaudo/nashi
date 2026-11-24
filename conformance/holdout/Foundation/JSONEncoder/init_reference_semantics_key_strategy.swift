// SPDX-License-Identifier: Apache-2.0
// A second reference sees a key strategy set through the first.
import Foundation
import ProbeKit

private func name(_ s: JSONEncoder.KeyEncodingStrategy) -> String {
    switch s {
    case .useDefaultKeys: return "useDefaultKeys"
    case .convertToSnakeCase: return "convertToSnakeCase"
    case .custom: return "custom"
    @unknown default: return "unknown"
    }
}

func probe_Foundation_JSONEncoder_init_reference_semantics_key_strategy(_ r: Recorder) {
    let a = JSONEncoder()
    let b = a
    b.keyEncodingStrategy = .convertToSnakeCase
    r.record("first", name(a.keyEncodingStrategy))
}
