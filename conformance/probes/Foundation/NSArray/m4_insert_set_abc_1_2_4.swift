// SPDX-License-Identifier: Apache-2.0
// M4: insert([a, b, c], at: [1, 2, 4]) on one, two, three, four: the contents.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_m4_insert_set_abc_1_2_4(_ r: Recorder) {
    let m = mstrs(["one", "two", "three", "four"])
    m.insert(["a", "b", "c"], at: IndexSet([1, 2, 4]))
    r.record("contents", texts(m))
}
