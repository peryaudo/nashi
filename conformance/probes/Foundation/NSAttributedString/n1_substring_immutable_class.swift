// SPDX-License-Identifier: Apache-2.0
// attributedSubstring of an immutable receiver: is the result mutable.
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

func probe_Foundation_NSAttributedString_n1_substring_immutable_class(_ r: Recorder) {
    let s = NSAttributedString(string: "abcdef", attributes: [key("k"): 1])
    let sub = s.attributedSubstring(from: rg(1, 3))
    r.record("mutable", sub is NSMutableAttributedString)
    r.record("string", sub.string)
}
