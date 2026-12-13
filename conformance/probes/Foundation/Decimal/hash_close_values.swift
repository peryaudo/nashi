// SPDX-License-Identifier: Apache-2.0
// Hashes of values that differ past a Double's precision (U8).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_hash_close_values(_ r: Recorder) {
    let a = dec("1.00000000000000000001")
    let b = dec("1.00000000000000000002")
    r.record("equal", a == b)
    r.record("hash_equal", a.hashValue == b.hashValue)
    var h1 = Hasher()
    var h2 = Hasher()
    h1.combine(a)
    h2.combine(b)
    r.record("combine_equal", h1.finalize() == h2.finalize())
    r.record("set_count", Set([a, b]).count)
}
