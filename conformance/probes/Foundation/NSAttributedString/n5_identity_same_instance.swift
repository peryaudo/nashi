// SPDX-License-Identifier: Apache-2.0
// Two attributed strings holding one Swift class instance: equal.
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

func probe_Foundation_NSAttributedString_n5_identity_same_instance(_ r: Recorder) {
    final class Box {}
    let box = Box()
    let a = NSAttributedString(string: "ab", attributes: [key("k"): box])
    let b = NSAttributedString(string: "ab", attributes: [key("k"): box])
    r.record("equal", a.isEqual(to: b))
}
