// SPDX-License-Identifier: Apache-2.0
// U18: enumerateAttribute(k) with .reverse over "abcdef" with k on 2..4: each call's range and value in order.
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

func probe_Foundation_NSAttributedString_u18_reverse_attribute_absent(_ r: Recorder) {
    let m = make("abcdef", [(2, 2, "k", 1)])
    var calls: [String] = []
    m.enumerateAttribute(key("k"), in: rg(0, 6), options: .reverse) { v, range, _ in
        calls.append("\(range.location)+\(range.length):\(show(v))")
    }
    r.record("calls", calls)
}
