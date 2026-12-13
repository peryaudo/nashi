// SPDX-License-Identifier: Apache-2.0
// Description of a stretch whose value is a dictionary.
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

func probe_Foundation_NSAttributedString_n4_description_nested_dictionary(_ r: Recorder) {
    let s = NSAttributedString(string: "ab", attributes: [key("k"): ["x": 1] as NSDictionary])
    r.record("text", s.description)
}
