// SPDX-License-Identifier: Apache-2.0
// E6: enumerateObjects(at: {0, 2, 3}, options: .reverse) on p to t: texts and indexes in order.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_e6_at_1_3_reverse_other(_ r: Recorder) {
    let a = strs(["p", "q", "r", "s", "t"])
    var seen: [String?] = []
    var indexes: [Int] = []
    a.enumerateObjects(at: IndexSet([0, 2, 3]), options: .reverse, using: { x, i, _ in
        seen.append(x as? String)
        indexes.append(i)
    })
    r.record("texts", seen)
    r.record("indexes", indexes)
}
