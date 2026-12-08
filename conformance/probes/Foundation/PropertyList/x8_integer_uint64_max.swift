// SPDX-License-Identifier: Apache-2.0
// X8: the XML element of the integer NSNumber(value: UInt64.max).
import Foundation
import ProbeKit

/// The XML output for a one-element array holding the value, and the line of that element without its indentation, or nil when the write threw.
private func element(_ v: Any) -> String? {
    guard let d = try? PropertyListSerialization.data(fromPropertyList: [v], format: .xml, options: 0),
          let s = String(data: d, encoding: .utf8) else { return nil }
    let lines = s.components(separatedBy: "\n")
    guard let i = lines.firstIndex(of: "<array>"), i + 1 < lines.count else { return nil }
    var line = lines[i + 1]
    while line.hasPrefix("\t") { line.removeFirst() }
    return line
}

func probe_Foundation_PropertyList_x8_integer_uint64_max(_ r: Recorder) {
    r.record("element", element(NSNumber(value: UInt64.max)))
}
