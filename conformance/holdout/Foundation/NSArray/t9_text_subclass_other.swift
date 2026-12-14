// SPDX-License-Identifier: Apache-2.0
// T9: debug text of an application NSArray subclass.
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

/// An NSArray subclass with the two primitive methods over a fixed list.
@objc(NashiT9ArrayOther)
private final class T9ArrayH: NSArray {
    override var count: Int { ["d"].count }
    override func object(at index: Int) -> Any { ["d"][index] }
}

func probe_Foundation_NSArray_t9_text_subclass_other(_ r: Recorder) {
    record(r, "subclass", T9ArrayH())
    record(r, "inside", NSArray(array: [T9ArrayH(), "z"]))
}
