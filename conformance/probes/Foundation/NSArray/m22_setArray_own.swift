// SPDX-License-Identifier: Apache-2.0
// M22: setArray with its own contents taken as a Swift array.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_m22_setArray_own(_ r: Recorder) {
    let m = mstrs(["a", "b"])
    m.setArray(m as! [Any])
    r.record("contents", texts(m))
}
