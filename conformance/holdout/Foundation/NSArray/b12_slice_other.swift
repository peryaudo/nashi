// SPDX-License-Identifier: Apache-2.0
// B12: an ArraySlice of strings held as Any, cast with as? NSArray: the result.
import Foundation
import ProbeKit

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_b12_slice_other(_ r: Recorder) {
    let s: ArraySlice<String> = ["t", "u v", "w"].dropLast()
    let x: Any = s
    let a = x as? NSArray
    r.record("cast_is_nil", a == nil)
    r.record("count", a?.count)
    r.record("is_string", a.map { v in (0..<v.count).map { v.object(at: $0) is NSString } })
    r.record("texts", a.map { texts($0) })
}
