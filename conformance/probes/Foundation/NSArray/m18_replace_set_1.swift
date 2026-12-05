// SPDX-License-Identifier: Apache-2.0
// M18: replaceObjects(at: [1], with: [z]) on a, b, c.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_m18_replace_set_1(_ r: Recorder) {
    let m = mstrs(["a", "b", "c"])
    m.replaceObjects(at: IndexSet([1]), with: ["z"] as [Any])
    r.record("contents", texts(m))
}
