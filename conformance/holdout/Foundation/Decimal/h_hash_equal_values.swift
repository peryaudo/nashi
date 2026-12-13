// SPDX-License-Identifier: Apache-2.0
// Hashing of other equal values.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_h_hash_equal_values(_ r: Recorder) {
    let a = dec("-42.50")
    let b = dec("-425") / 10
    r.record("equal", a == b)
    r.record("hash_equal", a.hashValue == b.hashValue)
    r.record("set_count", Set([a, b, dec("42.5")]).count)
    var h1 = Hasher()
    var h2 = Hasher()
    a.hash(into: &h1)
    b.hash(into: &h2)
    r.record("hash_into_equal", h1.finalize() == h2.finalize())
    let c = dec("123456789012345678901")
    let d = dec("123456789012345678902")
    r.record("close_hash_equal", c.hashValue == d.hashValue)
}
