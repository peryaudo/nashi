// SPDX-License-Identifier: Apache-2.0
// B11: the AnyHashables (_toCustomAnyHashable()) of two equal NSDictionaries made apart: equal, and equal hash values.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_b11_anyhashable_apart(_ r: Recorder) {
    let a = AnyHashable(NSDictionary(object: num(1), forKey: str("a")))
    let b = AnyHashable(NSDictionary(object: num(1), forKey: str("a")))
    r.record("equal", a == b)
    r.record("equal_hash_values", a.hashValue == b.hashValue)
}
