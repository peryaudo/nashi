// SPDX-License-Identifier: Apache-2.0
// B1: ["p", "", "q r"] as NSArray: whether each is NSString, and the texts.
import Foundation
import ProbeKit

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_b1_strings_other(_ r: Recorder) {
    let a = ["p", "", "q r"] as NSArray
    r.record("is_string", (0..<a.count).map { a.object(at: $0) is NSString })
    r.record("texts", texts(a))
}
