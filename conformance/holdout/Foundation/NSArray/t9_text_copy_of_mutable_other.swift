// SPDX-License-Identifier: Apache-2.0
// T9: debug text of copy() of an NSMutableArray.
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

func probe_Foundation_NSArray_t9_text_copy_of_mutable_other(_ r: Recorder) {
    let grown = NSMutableArray()
    grown.add("x")
    grown.add("y")
    record(r, "two", grown.copy() as! NSArray)
    grown.removeAllObjects()
    record(r, "emptied", grown.copy() as! NSArray)
}
