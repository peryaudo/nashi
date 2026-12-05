// SPDX-License-Identifier: Apache-2.0
// S14: sort(using: #selector(NSNumber.compare(_:))): the contents.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift integers.
private func mnums(_ v: [Int]) -> NSMutableArray { NSMutableArray(array: v) }

/// The elements of an NSArray in its order, each as an integer or nil.
private func ints(_ a: NSArray) -> [Int?] { (0..<a.count).map { (a.object(at: $0) as? NSNumber)?.intValue } }

func probe_Foundation_NSArray_s14_sort_selector_number(_ r: Recorder) {
    let m = mnums([3, 1, 2])
    m.sort(using: #selector(NSNumber.compare(_:)))
    r.record("contents", ints(m))
}
