// SPDX-License-Identifier: Apache-2.0
// A1: attributes(at: 3) of "abcdef" with k on location 0, length 4 and j on location 2, length 4.
import Foundation
import ProbeKit

/// A value as text: the integer of an NSNumber, "nil" for no value, "other" for anything else.
private func show(_ v: Any?) -> String {
    guard let v else { return "nil" }
    if let n = v as? NSNumber { return "\(n.intValue)" }
    return "other"
}

/// A dictionary of attributes as "name=value" texts sorted by name.
private func entries(_ d: [NSAttributedString.Key: Any]) -> [String] {
    d.map { "\($0.key.rawValue)=\(show($0.value))" }.sorted()
}

/// A mutable attributed string of the characters, with each stretch (location, length, name,
/// integer) added in turn by addAttribute(_:value:range:).
private func make(_ text: String, _ stretches: [(Int, Int, String, Int)]) -> NSMutableAttributedString {
    let m = NSMutableAttributedString(string: text)
    for (location, length, name, value) in stretches {
        m.addAttribute(NSAttributedString.Key(name), value: NSNumber(value: value), range: NSRange(location: location, length: length))
    }
    return m
}

func probe_Foundation_NSAttributedString_a1_attributes_two_names(_ r: Recorder) {
    let m = make("abcdef", [(0, 4, "k", 1), (2, 4, "j", 2)])
    r.record("attributes", entries(m.attributes(at: 3, effectiveRange: nil)))
}
