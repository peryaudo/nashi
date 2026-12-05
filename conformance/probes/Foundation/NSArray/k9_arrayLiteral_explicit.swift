// SPDX-License-Identifier: Apache-2.0
// K9: NSArray(arrayLiteral: 1, 2) as an explicit call: the count and the elements.
import Foundation
import ProbeKit

/// The elements of an NSArray in its order, each as an integer or nil.
private func ints(_ a: NSArray) -> [Int?] { (0..<a.count).map { (a.object(at: $0) as? NSNumber)?.intValue } }

func probe_Foundation_NSArray_k9_arrayLiteral_explicit(_ r: Recorder) {
    let a = NSArray(arrayLiteral: 1, 2)
    r.record("count", a.count)
    r.record("values", ints(a))
}
