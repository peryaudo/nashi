// SPDX-License-Identifier: Apache-2.0
// K10: #selector(NSNumber.compare(_:)) accepted by sort(using:): the contents afterwards.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift integers.
private func mnums(_ v: [Int]) -> NSMutableArray { NSMutableArray(array: v) }

/// The elements of an NSArray in its order, each as an integer or nil.
private func ints(_ a: NSArray) -> [Int?] { (0..<a.count).map { (a.object(at: $0) as? NSNumber)?.intValue } }

func probe_Foundation_NSArray_k10_selector_sort(_ r: Recorder) {
    let m = mnums([3, 1, 2])
    m.sort(using: #selector(NSNumber.compare(_:)))
    r.record("contents", ints(m))
}
