// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g10_range_codable(_ r: Recorder) {
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", big(x.length)] : [false, big(x.location), big(x.length)] }
    let encoded = try? JSONEncoder().encode([NSRange(location: 3, length: 4)])
    r.record("encoded_nil", encoded == nil)
    r.record("text", encoded.flatMap { String(data: $0, encoding: .utf8) } ?? "<nil>")
    let back = encoded.flatMap { try? JSONDecoder().decode([NSRange].self, from: $0) }
    r.record("decoded", back.map { $0.map { rng($0) } } ?? [])
    let bad = try? JSONDecoder().decode([NSRange].self, from: Data("[[3]]".utf8))
    r.record("short_input_throws", bad == nil)
}
