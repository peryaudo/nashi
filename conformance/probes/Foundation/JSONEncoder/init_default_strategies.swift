// SPDX-License-Identifier: Apache-2.0
// A new encoder has the documented default strategies; the key strategy default is stated on the case page.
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

private func name(_ s: JSONEncoder.DataEncodingStrategy) -> String {
    switch s {
    case .deferredToData: return "deferredToData"
    case .base64: return "base64"
    case .custom: return "custom"
    @unknown default: return "unknown"
    }
}

private func name(_ s: JSONEncoder.NonConformingFloatEncodingStrategy) -> String {
    switch s {
    case .throw: return "throw"
    case .convertToString(let p, let n, let nan): return "convertToString(\(p),\(n),\(nan))"
    @unknown default: return "unknown"
    }
}

func probe_Foundation_JSONEncoder_init_default_strategies(_ r: Recorder) {
    let e = JSONEncoder()
    r.record("key", name(e.keyEncodingStrategy))
    var dateIsDeferred = false
    if case .deferredToDate = e.dateEncodingStrategy { dateIsDeferred = true }
    r.record("dateIsDeferredToDate", dateIsDeferred)
    r.record("data", name(e.dataEncodingStrategy))
    r.record("float", name(e.nonConformingFloatEncodingStrategy))
}
