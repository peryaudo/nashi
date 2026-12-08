// SPDX-License-Identifier: Apache-2.0
// M7: the behavior of the public probe m7_replace_attributed, with other inputs.
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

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

/// The attributes of every index in turn, each as its entries joined by ",".
private func cells(_ s: NSAttributedString) -> [String] {
    (0..<s.length).map { entries(s.attributes(at: $0, effectiveRange: nil)).joined(separator: ",") }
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

func probe_Foundation_NSAttributedString_m7_replace_attributed_other(_ r: Recorder) {
    let m = make("abcdefg", [(0, 7, "x", 3)])
    m.replaceCharacters(in: rg(2, 4), with: NSAttributedString(string: "PQ", attributes: [key("y"): num(4), key("x"): num(5)]))
    r.record("string", m.string)
    r.record("cells", cells(m))
}
