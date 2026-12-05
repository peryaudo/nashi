// SPDX-License-Identifier: Apache-2.0
// M5: insert of one object with a set of two indexes: the contents. May end the process.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_m5_one_object_two_indexes(_ r: Recorder) {
    let m = mstrs(["a", "b", "c"])
    m.insert(["x"], at: IndexSet([1, 2]))
    r.record("contents", texts(m))
}
