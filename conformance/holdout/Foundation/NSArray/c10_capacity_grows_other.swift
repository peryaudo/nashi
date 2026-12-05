// SPDX-License-Identifier: Apache-2.0
// C10: NSMutableArray(capacity: 5) after 37 calls of add(_:): the count.
import Foundation
import ProbeKit

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

func probe_Foundation_NSArray_c10_capacity_grows_other(_ r: Recorder) {
    let m = NSMutableArray(capacity: 5)
    for i in 0..<37 { m.add(i * 2) }
    r.record("count", m.count)
    r.record("last", int(m.lastObject))
}
