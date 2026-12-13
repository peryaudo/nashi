// SPDX-License-Identifier: Apache-2.0
// Hash values of 1 and 1.0 (U8).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_hash_equal_representations(_ r: Recorder) {
    let a = Decimal(1)
    let b = dec("1.0")
    r.record("equal", a == b)
    r.record("hash_equal", a.hashValue == b.hashValue)
    var h1 = Hasher()
    var h2 = Hasher()
    a.hash(into: &h1)
    b.hash(into: &h2)
    r.record("hash_into_equal", h1.finalize() == h2.finalize())
}
