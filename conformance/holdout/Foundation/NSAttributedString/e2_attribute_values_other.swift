// SPDX-License-Identifier: Apache-2.0
// E2: the behavior of the public probe e2_attribute_values, with other inputs.
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

/// A value as text: the integer of an NSNumber, "nil" for no value, "other" for anything else.
private func show(_ v: Any?) -> String {
    guard let v else { return "nil" }
    if let n = v as? NSNumber { return "\(n.intValue)" }
    return "other"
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

func probe_Foundation_NSAttributedString_e2_attribute_values_other(_ r: Recorder) {
    let m = make("abcdefg", [(0, 1, "x", 9), (1, 4, "x", 8), (5, 2, "x", 7)])
    var calls: [String] = []
    m.enumerateAttribute(key("x"), in: rg(0, 7)) { v, range, _ in
        calls.append("\(range.location)+\(range.length):\(show(v))")
    }
    r.record("calls", calls)
}
