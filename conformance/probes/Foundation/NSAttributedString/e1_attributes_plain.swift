// SPDX-License-Identifier: Apache-2.0
// E1: enumerateAttributes over a plain "abcdef": each call's range and attributes.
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

func probe_Foundation_NSAttributedString_e1_attributes_plain(_ r: Recorder) {
    let s = NSAttributedString(string: "abcdef")
    var calls: [String] = []
    s.enumerateAttributes(in: rg(0, 6)) { d, range, _ in
        calls.append("\(range.location)+\(range.length):" + entries(d).joined(separator: ","))
    }
    r.record("calls", calls)
}
