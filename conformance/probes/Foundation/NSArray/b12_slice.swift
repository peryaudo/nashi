// SPDX-License-Identifier: Apache-2.0
// B12: an ArraySlice of two strings as NSArray: the count and elements.
import Foundation
import ProbeKit

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_b12_slice(_ r: Recorder) {
    let s: ArraySlice<String> = ["z", "a", "b"].dropFirst()
    let a = s as NSArray
    r.record("count", a.count)
    r.record("is_string", (0..<a.count).map { a.object(at: $0) is NSString })
    r.record("texts", texts(a))
}
