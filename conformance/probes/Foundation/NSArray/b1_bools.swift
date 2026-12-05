// SPDX-License-Identifier: Apache-2.0
// B1: [true, false] as NSArray: as? Bool on each element, and the values.
import Foundation
import ProbeKit

/// The elements of an NSArray in its order, each as an integer or nil.
private func ints(_ a: NSArray) -> [Int?] { (0..<a.count).map { (a.object(at: $0) as? NSNumber)?.intValue } }

func probe_Foundation_NSArray_b1_bools(_ r: Recorder) {
    let a = [true, false] as NSArray
    r.record("as_bool", (0..<a.count).map { a.object(at: $0) as? Bool })
    r.record("ints", ints(a))
}
