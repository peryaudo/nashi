// SPDX-License-Identifier: Apache-2.0
// U7: a Swift String "v" stored under k, read back with as? String.
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

func probe_Foundation_NSAttributedString_u7_swift_string(_ r: Recorder) {
    let m = NSMutableAttributedString(string: "abc")
    m.addAttribute(key("k"), value: "v", range: rg(0, 3))
    r.record("string", m.attribute(key("k"), at: 1, effectiveRange: nil) as? String)
}
