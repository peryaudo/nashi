// SPDX-License-Identifier: Apache-2.0
// E1: enumerateObjects(_:) on the strings a to e: the texts and the indexes in the order handed over.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_e1_enumerate_order(_ r: Recorder) {
    let a = strs(["a", "b", "c", "d", "e"])
    var seen: [String?] = []
    var indexes: [Int] = []
    a.enumerateObjects({ x, i, _ in
        seen.append(x as? String)
        indexes.append(i)
    })
    r.record("texts", seen)
    r.record("indexes", indexes)
}
