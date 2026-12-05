// SPDX-License-Identifier: Apache-2.0
// E6: enumerateObjects(at:) with the whole range.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_e6_at_whole(_ r: Recorder) {
    let a = strs(["a", "b", "c", "d", "e"])
    var seen: [String?] = []
    var indexes: [Int] = []
    a.enumerateObjects(at: IndexSet(integersIn: 0..<5), options: [], using: { x, i, _ in
        seen.append(x as? String)
        indexes.append(i)
    })
    r.record("texts", seen)
    r.record("indexes", indexes)
}
