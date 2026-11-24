// SPDX-License-Identifier: Apache-2.0
// dataEncodingStrategy returns the case that was assigned.
import Foundation
import ProbeKit

private func name(_ s: JSONEncoder.DataEncodingStrategy) -> String {
    switch s {
    case .deferredToData: return "deferredToData"
    case .base64: return "base64"
    case .custom: return "custom"
    @unknown default: return "unknown"
    }
}

func probe_Foundation_JSONEncoder_data_set_and_read_back(_ r: Recorder) {
    let e = JSONEncoder()
    var seen: [String] = []
    e.dataEncodingStrategy = .deferredToData
    seen.append(name(e.dataEncodingStrategy))
    e.dataEncodingStrategy = .custom { _, _ in }
    seen.append(name(e.dataEncodingStrategy))
    e.dataEncodingStrategy = .base64
    seen.append(name(e.dataEncodingStrategy))
    r.record("strategies", seen)
}
