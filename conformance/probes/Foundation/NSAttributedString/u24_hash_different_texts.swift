// SPDX-License-Identifier: Apache-2.0
// U24: hash of "abcd" and "wxyz" compared (equal means the hash ignores the characters).
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

/// A range as [location, length].
private func pair(_ range: NSRange) -> [Int] { [range.location, range.length] }

func probe_Foundation_NSAttributedString_u24_hash_different_texts(_ r: Recorder) {
    let a = NSAttributedString(string: "abcd")
    let b = NSAttributedString(string: "wxyz")
    r.record("same", a.hash == b.hash)
}
