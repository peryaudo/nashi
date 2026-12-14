// SPDX-License-Identifier: Apache-2.0
// T9: debug text of subarray(with:) taken as NSArray.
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

func probe_Foundation_NSArray_t9_text_subarray(_ r: Recorder) {
    let a = NSArray(array: ["a", "b", "c"])
    record(r, "length0", a.subarray(with: NSRange(location: 1, length: 0)) as NSArray)
    record(r, "length1", a.subarray(with: NSRange(location: 1, length: 1)) as NSArray)
    record(r, "length2", a.subarray(with: NSRange(location: 1, length: 2)) as NSArray)
}
