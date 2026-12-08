// SPDX-License-Identifier: Apache-2.0
// C3: init(attributedString:) of "abcd" with k=1 on location 1, length 2: string and the attributes of every index.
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

func probe_Foundation_NSAttributedString_c3_init_attributed_cells(_ r: Recorder) {
    let source = make("abcd", [(1, 2, "k", 1)])
    let s = NSAttributedString(attributedString: source)
    r.record("string", s.string)
    r.record("cells", cells(s))
}
