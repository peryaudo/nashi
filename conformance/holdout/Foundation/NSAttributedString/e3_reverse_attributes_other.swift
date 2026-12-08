// SPDX-License-Identifier: Apache-2.0
// E3/U18: the behavior of the public probe e3_reverse_attributes, with other inputs.
import Foundation
import ProbeKit

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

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

func probe_Foundation_NSAttributedString_e3_reverse_attributes_other(_ r: Recorder) {
    let m = make("abcdefgh", [(0, 3, "x", 1), (3, 1, "x", 2), (4, 4, "y", 3)])
    var calls: [String] = []
    m.enumerateAttributes(in: rg(0, 8), options: .reverse) { d, range, _ in
        calls.append("\(range.location)+\(range.length):" + entries(d).joined(separator: ","))
    }
    r.record("calls", calls)
}
