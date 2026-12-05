// SPDX-License-Identifier: Apache-2.0
// C10: NSMutableArray(capacity: 2) after 20 calls of add(_:): the count.
import Foundation
import ProbeKit

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

func probe_Foundation_NSArray_c10_capacity_grows(_ r: Recorder) {
    let m = NSMutableArray(capacity: 2)
    for i in 0..<20 { m.add(i) }
    r.record("count", m.count)
    r.record("last", int(m.lastObject))
}
