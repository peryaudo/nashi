// SPDX-License-Identifier: Apache-2.0
// M5: insert of two objects with a set of one index: the contents. May end the process.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_m5_two_objects_one_index(_ r: Recorder) {
    let m = mstrs(["a", "b", "c"])
    m.insert(["x", "y"], at: IndexSet([1]))
    r.record("contents", texts(m))
}
