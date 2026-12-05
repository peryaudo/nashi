// SPDX-License-Identifier: Apache-2.0
// X4: 10000 numbers added one by one: count, index(of:) of the last, lastObject; after removing the first half, count and firstObject.
import Foundation
import ProbeKit

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

/// A search result, or nil when it is NSNotFound.
private func found(_ i: Int) -> Int? { i == NSNotFound ? nil : i }

func probe_Foundation_NSArray_x4_size(_ r: Recorder) {
    let m = NSMutableArray()
    for i in 0..<10000 { m.add(i) }
    r.record("count", m.count)
    r.record("index_last", found(m.index(of: 9999)))
    r.record("last", int(m.lastObject))
    m.removeObjects(in: NSRange(location: 0, length: 5000))
    r.record("count_after", m.count)
    r.record("first_after", int(m.firstObject))
}
