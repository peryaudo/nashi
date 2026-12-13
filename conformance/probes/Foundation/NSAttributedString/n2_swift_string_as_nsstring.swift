// SPDX-License-Identifier: Apache-2.0
// Swift String under k read back as NSString.
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

func probe_Foundation_NSAttributedString_n2_swift_string_as_nsstring(_ r: Recorder) {
    let m = NSMutableAttributedString(string: "abc")
    m.addAttribute(key("k"), value: "hi", range: rg(0, 3))
    let v = m.attribute(key("k"), at: 1, effectiveRange: nil)
    r.record("isNSString", (v as? NSString) != nil)
    r.record("text", (v as? NSString).map { $0 as String })
}
