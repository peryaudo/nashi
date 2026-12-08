// SPDX-License-Identifier: Apache-2.0
// U26: description of "abcd" with k = "v" on 0..2 and k = "w" on 2..4.
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

func probe_Foundation_NSAttributedString_u26_description_two_stretches(_ r: Recorder) {
    let m = NSMutableAttributedString(string: "abcd")
    m.addAttribute(key("k"), value: "v", range: rg(0, 2))
    m.addAttribute(key("k"), value: "w", range: rg(2, 2))
    r.record("text", m.description)
}
