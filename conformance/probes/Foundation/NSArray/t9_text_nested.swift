// SPDX-License-Identifier: Apache-2.0
// T9: the text of debugDescription and String(reflecting:) of an NSArray holding arrays.
import Foundation
import ProbeKit

/// The text with the digits of every "0x" address replaced by one fixed word.
private func noAddresses(_ s: String) -> String {
    let parts = s.components(separatedBy: "0x")
    let tails = parts.dropFirst().map { "ADDR" + String($0.drop(while: { $0.isHexDigit })) }
    return ([parts[0]] + tails).joined(separator: "0x")
}

func probe_Foundation_NSArray_t9_text_nested(_ r: Recorder) {
    let a = NSArray(array: [NSArray(array: ["a"]), NSArray(), "b"])
    r.record("debug_description", noAddresses(a.debugDescription))
    r.record("reflecting", noAddresses(String(reflecting: a)))
}
