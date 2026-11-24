// SPDX-License-Identifier: Apache-2.0
// Arrays nested two hundred deep encode.
import Foundation
import ProbeKit

private indirect enum Nest: Encodable {
    case leaf
    case wrap(Nest)
    func encode(to encoder: any Encoder) throws {
        var c = encoder.unkeyedContainer()
        if case .wrap(let inner) = self { try c.encode(inner) }
    }
}

func probe_Foundation_JSONEncoder_encode_deep_nesting(_ r: Recorder) {
    var v = Nest.leaf
    for _ in 0..<199 { v = .wrap(v) }
    let e = JSONEncoder()
    let s = (try? e.encode(v)).flatMap { String(data: $0, encoding: .utf8) }
    r.record("count", s?.count)
    r.record("asExpected", s == String(repeating: "[", count: 200) + String(repeating: "]", count: 200))
}
