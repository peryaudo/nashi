// SPDX-License-Identifier: Apache-2.0
// X4: addAttribute(k, value: 1, range: location -1, length 0) on abcdef: the string (may end the process).
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

func probe_Foundation_NSAttributedString_x4_add_negative_empty(_ r: Recorder) {
    let m = NSMutableAttributedString(string: "abcdef")
    m.addAttribute(key("k"), value: 1, range: rg(-1, 0))
    r.record("string", m.string)
}
