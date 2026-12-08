// SPDX-License-Identifier: Apache-2.0
// U7: an NSObject stored under k comes back as the same object.
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

/// An object of the probe's own, compared by identity.
private final class Box: NSObject {}

func probe_Foundation_NSAttributedString_u7_object_identity(_ r: Recorder) {
    let box = Box()
    let m = NSMutableAttributedString(string: "abc")
    m.addAttribute(key("k"), value: box, range: rg(0, 3))
    let back = m.attribute(key("k"), at: 1, effectiveRange: nil) as AnyObject?
    r.record("same", back === box)
}
