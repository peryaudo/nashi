// SPDX-License-Identifier: Apache-2.0
// nonConformingFloatEncodingStrategy returns the case and the strings that were assigned.
import Foundation
import ProbeKit

private func name(_ s: JSONEncoder.NonConformingFloatEncodingStrategy) -> String {
    switch s {
    case .throw: return "throw"
    case .convertToString(let p, let n, let nan): return "convertToString(\(p),\(n),\(nan))"
    @unknown default: return "unknown"
    }
}

func probe_Foundation_JSONEncoder_float_set_and_read_back(_ r: Recorder) {
    let e = JSONEncoder()
    var seen: [String] = []
    e.nonConformingFloatEncodingStrategy = .convertToString(positiveInfinity: "p", negativeInfinity: "n", nan: "x")
    seen.append(name(e.nonConformingFloatEncodingStrategy))
    e.nonConformingFloatEncodingStrategy = .throw
    seen.append(name(e.nonConformingFloatEncodingStrategy))
    r.record("strategies", seen)
}
