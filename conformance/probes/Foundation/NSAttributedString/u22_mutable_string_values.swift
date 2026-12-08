// SPDX-License-Identifier: Apache-2.0
// U22: isEqual(to:) of "ab" with k holding two different NSMutableString objects of the text "v".
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

func probe_Foundation_NSAttributedString_u22_mutable_string_values(_ r: Recorder) {
    let a = NSAttributedString(string: "ab", attributes: [key("k"): NSMutableString(string: "v")])
    let b = NSAttributedString(string: "ab", attributes: [key("k"): NSMutableString(string: "v")])
    r.record("equal", a.isEqual(to: b))
}
