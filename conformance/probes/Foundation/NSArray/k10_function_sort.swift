// SPDX-License-Identifier: Apache-2.0
// K10: a closure literal capturing nothing as the function of sort(_:context:): the contents afterwards.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift integers.
private func mnums(_ v: [Int]) -> NSMutableArray { NSMutableArray(array: v) }

/// The elements of an NSArray in its order, each as an integer or nil.
private func ints(_ a: NSArray) -> [Int?] { (0..<a.count).map { (a.object(at: $0) as? NSNumber)?.intValue } }

func probe_Foundation_NSArray_k10_function_sort(_ r: Recorder) {
    let m = mnums([3, 1, 2])
    m.sort({ x, y, _ in
        (x as! NSNumber).intValue - (y as! NSNumber).intValue
    }, context: nil)
    r.record("contents", ints(m))
}
