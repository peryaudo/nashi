// SPDX-License-Identifier: Apache-2.0
// U24: hash of "abcd" with and without k on the whole compared (equal means the characters alone are hashed).
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSAttributedString_u24_hash_with_without_attribute(_ r: Recorder) {
    let a = NSAttributedString(string: "abcd")
    let b = NSAttributedString(string: "abcd", attributes: [key("k"): num(1)])
    r.record("same", a.hash == b.hash)
}
