// SPDX-License-Identifier: Apache-2.0
// U26: description of "ab" with k holding a String with spaces and a semicolon.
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

func probe_Foundation_NSAttributedString_u26_description_value_with_spaces(_ r: Recorder) {
    let s = NSAttributedString(string: "ab", attributes: [key("k"): "a b;c"])
    r.record("text", s.description)
}
