// SPDX-License-Identifier: Apache-2.0
// M2: addObjects(from: []) onto a, b.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_m2_addObjects_empty(_ r: Recorder) {
    let m = mstrs(["a", "b"])
    m.addObjects(from: [])
    r.record("contents", texts(m))
}
