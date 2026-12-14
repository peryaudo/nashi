// SPDX-License-Identifier: Apache-2.0
// N15: debug text of numeric arrays from direct construction, adding, and slicing.
import Foundation
import ProbeKit

private func recordDebugText(_ r: Recorder, _ key: String, _ array: NSArray) {
    let parts = array.debugDescription.components(separatedBy: "0x")
    let tails = parts.dropFirst().map { "ADDR" + String($0.drop(while: { $0.isHexDigit })) }
    r.record(key, ([parts[0]] + tails).joined(separator: "0x"))
}

func probe_Foundation_NSArray_n15_text_derived_numbers(_ r: Recorder) {
    let first = NSNumber(value: -7)
    let second = NSNumber(value: 2.5)
    let source = NSArray(array: [NSNumber(value: 99), first, second])

    recordDebugText(r, "empty_direct", NSArray(array: []))
    recordDebugText(r, "empty_subarray", source.subarray(with: NSRange(location: 1, length: 0)) as NSArray)

    recordDebugText(r, "single_direct", NSArray(array: [first]))
    recordDebugText(r, "single_adding", NSArray().adding(first) as NSArray)
    recordDebugText(r, "single_subarray", source.subarray(with: NSRange(location: 1, length: 1)) as NSArray)

    let single = NSArray(array: [first])
    recordDebugText(r, "pair_direct", NSArray(array: [first, second]))
    recordDebugText(r, "pair_adding", single.adding(second) as NSArray)
    recordDebugText(r, "pair_subarray", source.subarray(with: NSRange(location: 1, length: 2)) as NSArray)
}
