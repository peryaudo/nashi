// SPDX-License-Identifier: Apache-2.0
// keyEncodingStrategy returns the case that was assigned.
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

func probe_Foundation_JSONEncoder_key_set_and_read_back(_ r: Recorder) {
    let e = JSONEncoder()
    var seen: [String] = [name(e.keyEncodingStrategy)]
    e.keyEncodingStrategy = .convertToSnakeCase
    seen.append(name(e.keyEncodingStrategy))
    e.keyEncodingStrategy = .custom { $0.last! }
    seen.append(name(e.keyEncodingStrategy))
    e.keyEncodingStrategy = .useDefaultKeys
    seen.append(name(e.keyEncodingStrategy))
    r.record("strategies", seen)
}
