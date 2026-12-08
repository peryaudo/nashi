// SPDX-License-Identifier: Apache-2.0
// U5: string of a mutable "abcd" read into a variable, then the receiver changed: the variable.
import Foundation
import ProbeKit

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

func probe_Foundation_NSAttributedString_u5_string_value_after_change(_ r: Recorder) {
    let m = NSMutableAttributedString(string: "abcd")
    let text = m.string
    m.replaceCharacters(in: rg(0, 2), with: "XYZ")
    r.record("text", text)
}
