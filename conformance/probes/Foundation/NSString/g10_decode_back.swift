// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g10_decode_back(_ r: Recorder) {
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", big(x.length)] : [false, big(x.location), big(x.length)] }
    let encoded = try? JSONEncoder().encode([NSRange(location: 3, length: 4)])
    let back = encoded.flatMap { try? JSONDecoder().decode([NSRange].self, from: $0) }
    r.record("nil", back == nil)
    r.record("decoded", (back ?? []).map { rng($0) })
}
