// SPDX-License-Identifier: Apache-2.0
// E2: enumerateObjects(options: .reverse, using:) on the strings a to e: texts and indexes in order.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_e2_options_reverse(_ r: Recorder) {
    let a = strs(["a", "b", "c", "d", "e"])
    var seen: [String?] = []
    var indexes: [Int] = []
    a.enumerateObjects(options: .reverse, using: { x, i, _ in
        seen.append(x as? String)
        indexes.append(i)
    })
    r.record("texts", seen)
    r.record("indexes", indexes)
}
