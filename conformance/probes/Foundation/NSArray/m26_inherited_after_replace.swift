// SPDX-License-Identifier: Apache-2.0
// M26: after m.replaceObject(at: 2, with: 'z'), count, firstObject, lastObject, contains and index(of:) of the changed element.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// A string element as a Swift string, or nil when it is not one.
private func text(_ x: Any?) -> String? { x as? String }

/// A search result, or nil when it is NSNotFound.
private func found(_ i: Int) -> Int? { i == NSNotFound ? nil : i }

func probe_Foundation_NSArray_m26_inherited_after_replace(_ r: Recorder) {
    let m = mstrs(["a", "b", "c"])
    m.replaceObject(at: 2, with: "z")
    r.record("count", m.count)
    r.record("first", text(m.firstObject))
    r.record("last", text(m.lastObject))
    r.record("contains", m.contains("z"))
    r.record("index", found(m.index(of: "z")))
}
