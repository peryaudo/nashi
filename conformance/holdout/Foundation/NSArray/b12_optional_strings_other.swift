// SPDX-License-Identifier: Apache-2.0
// B12: another [String?] as NSArray: the count, the second element and the texts.
import Foundation
import ProbeKit

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_b12_optional_strings_other(_ r: Recorder) {
    let s: [String?] = ["p q", nil]
    let a = s as NSArray
    r.record("count", a.count)
    r.record("second_is_null", a.object(at: 1) is NSNull)
    r.record("is_string", (0..<a.count).map { a.object(at: $0) is NSString })
    r.record("texts", texts(a))
}
