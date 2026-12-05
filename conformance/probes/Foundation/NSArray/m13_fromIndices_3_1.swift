// SPDX-License-Identifier: Apache-2.0
// M13: removeObjects(fromIndices: [3, 1], numIndices: 2), unsorted.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_m13_fromIndices_3_1(_ r: Recorder) {
    let m = mstrs(["one", "a", "two", "b", "three", "four"])
    var indexes: [Int] = [3, 1]
    indexes.withUnsafeMutableBufferPointer { p in
        m.removeObjects(fromIndices: p.baseAddress!, numIndices: 2)
    }
    r.record("contents", texts(m))
}
