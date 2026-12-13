// SPDX-License-Identifier: Apache-2.0
// Text equality of composed and decomposed e-acute.
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

func probe_Foundation_NSAttributedString_n3_equal_composed_decomposed(_ r: Recorder) {
    let a = NSAttributedString(string: "\u{E9}")
    let b = NSAttributedString(string: "e\u{301}")
    r.record("lengths", [a.length, b.length])
    r.record("isEqual", a.isEqual(to: b))
    r.record("equals", a == b)
}
