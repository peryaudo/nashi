// SPDX-License-Identifier: Apache-2.0
// U22: isEqual(to:) of "ab" with k = NSNumber(value: 1) against k = NSNumber(value: 1.0).
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

func probe_Foundation_NSAttributedString_u22_number_int_double(_ r: Recorder) {
    let a = NSAttributedString(string: "ab", attributes: [key("k"): NSNumber(value: 1)])
    let b = NSAttributedString(string: "ab", attributes: [key("k"): NSNumber(value: 1.0)])
    r.record("equal", a.isEqual(to: b))
}
