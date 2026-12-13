// SPDX-License-Identifier: Apache-2.0
// Swift Int 5 under k read back as NSNumber.
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

func probe_Foundation_NSAttributedString_n2_swift_int_as_nsnumber(_ r: Recorder) {
    let m = NSMutableAttributedString(string: "abc")
    m.addAttribute(key("k"), value: 5, range: rg(0, 3))
    let v = m.attribute(key("k"), at: 1, effectiveRange: nil)
    r.record("isNSNumber", (v as? NSNumber) != nil)
    r.record("intValue", (v as? NSNumber)?.intValue)
}
