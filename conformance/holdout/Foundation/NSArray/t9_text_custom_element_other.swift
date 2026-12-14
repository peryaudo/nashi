// SPDX-License-Identifier: Apache-2.0
// T9: which description of an element the debug text shows.
import Foundation
import ProbeKit

/// The text with the digits of every "0x" address replaced by one fixed word.
private func noAddresses(_ s: String) -> String {
    let parts = s.components(separatedBy: "0x")
    let tails = parts.dropFirst().map { "ADDR" + String($0.drop(while: { $0.isHexDigit })) }
    return ([parts[0]] + tails).joined(separator: "0x")
}

/// Records the debug text of an array and whether String(reflecting:) gives the same.
private func record(_ r: Recorder, _ key: String, _ a: NSArray) {
    r.record(key, noAddresses(a.debugDescription))
    r.record(key + "_reflecting_same", String(reflecting: a) == a.debugDescription)
}

/// An element whose two descriptions differ.
private final class T9BoxH: NSObject {
    override var description: String { "short (x)" }
    override var debugDescription: String { "long (y)" }
}

func probe_Foundation_NSArray_t9_text_custom_element_other(_ r: Recorder) {
    record(r, "custom", NSMutableArray(array: [T9BoxH()]))
}
