// SPDX-License-Identifier: Apache-2.0
// M19: replaceObjects(at:with:) with two indexes and one object. May end the process.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_m19_two_indexes_one_object(_ r: Recorder) {
    let m = mstrs(["a", "b", "c"])
    m.replaceObjects(at: IndexSet([0, 2]), with: ["x"])
    r.record("contents", texts(m))
}
