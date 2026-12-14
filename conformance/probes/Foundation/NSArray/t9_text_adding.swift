// SPDX-License-Identifier: Apache-2.0
// T9: debug text of adding(_:) and addingObjects(from:) taken as NSArray.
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

func probe_Foundation_NSArray_t9_text_adding(_ r: Recorder) {
    record(r, "adding_to_empty", NSArray().adding("a") as NSArray)
    record(r, "adding", NSArray(array: ["a", "b"]).adding("c") as NSArray)
    record(r, "adding_from", NSArray(array: ["a"]).addingObjects(from: ["b"]) as NSArray)
}
