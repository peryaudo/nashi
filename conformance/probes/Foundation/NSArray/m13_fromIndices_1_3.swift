// SPDX-License-Identifier: Apache-2.0
// M13: removeObjects(fromIndices: [1, 3], numIndices: 2) on one, a, two, b, three, four.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_m13_fromIndices_1_3(_ r: Recorder) {
    let m = mstrs(["one", "a", "two", "b", "three", "four"])
    var indexes: [Int] = [1, 3]
    indexes.withUnsafeMutableBufferPointer { p in
        m.removeObjects(fromIndices: p.baseAddress!, numIndices: 2)
    }
    r.record("contents", texts(m))
}
