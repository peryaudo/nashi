// SPDX-License-Identifier: Apache-2.0
// M1: add(_:) three times: the contents in order.
import Foundation
import ProbeKit

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_m1_add_three(_ r: Recorder) {
    let m = NSMutableArray()
    m.add("a")
    m.add("b")
    m.add("c")
    r.record("contents", texts(m))
}
