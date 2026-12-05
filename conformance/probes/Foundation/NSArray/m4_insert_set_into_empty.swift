// SPDX-License-Identifier: Apache-2.0
// M4: insert of one object at {0} of an empty receiver.
import Foundation
import ProbeKit

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_m4_insert_set_into_empty(_ r: Recorder) {
    let m = NSMutableArray()
    m.insert(["a"], at: IndexSet([0]))
    r.record("contents", texts(m))
}
