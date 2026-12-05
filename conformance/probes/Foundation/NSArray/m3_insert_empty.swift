// SPDX-License-Identifier: Apache-2.0
// M3: insert(_:at: 0) on an empty array: the contents.
import Foundation
import ProbeKit

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_m3_insert_empty(_ r: Recorder) {
    let m = NSMutableArray()
    m.insert("x", at: 0)
    r.record("contents", texts(m))
}
