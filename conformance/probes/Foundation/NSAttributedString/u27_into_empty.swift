// SPDX-License-Identifier: Apache-2.0
// U27: replaceCharacters(in: location 0, length 0, with: "ab") on an empty mutable attributed string: attributes of every index.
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

/// The attributes of every index in turn, each as its entries joined by ",".
private func cells(_ s: NSAttributedString) -> [String] {
    (0..<s.length).map { entries(s.attributes(at: $0, effectiveRange: nil)).joined(separator: ",") }
}

func probe_Foundation_NSAttributedString_u27_into_empty(_ r: Recorder) {
    let m = NSMutableAttributedString(string: "")
    m.replaceCharacters(in: rg(0, 0), with: "ab")
    r.record("cells", cells(m))
}
