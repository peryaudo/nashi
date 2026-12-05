// SPDX-License-Identifier: Apache-2.0
// M14: removeObjects(fromIndices: [1, 1], numIndices: 2) on three elements. May end the process.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_m14_fromIndices_repeated(_ r: Recorder) {
    let m = mstrs(["a", "b", "c"])
    var indexes: [Int] = [1, 1]
    indexes.withUnsafeMutableBufferPointer { p in
        m.removeObjects(fromIndices: p.baseAddress!, numIndices: 2)
    }
    r.record("contents", texts(m))
}
