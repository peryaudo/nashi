// SPDX-License-Identifier: Apache-2.0
// M10: removeObjects(at: {1, 3}) on one, a, two, b, three, four.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_m10_removeObjects_at_example(_ r: Recorder) {
    let m = mstrs(["one", "a", "two", "b", "three", "four"])
    m.removeObjects(at: IndexSet([1, 3]))
    r.record("contents", texts(m))
}
