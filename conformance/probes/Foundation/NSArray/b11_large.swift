// SPDX-License-Identifier: Apache-2.0
// B11: 1000 Ints cast to NSArray: count, object(at: 999), index(of: 500), and the sum back as [Int].
import Foundation
import ProbeKit

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

/// A search result, or nil when it is NSNotFound.
private func found(_ i: Int) -> Int? { i == NSNotFound ? nil : i }

func probe_Foundation_NSArray_b11_large(_ r: Recorder) {
    let a = Array(0..<1000) as NSArray
    r.record("count", a.count)
    r.record("last", int(a.object(at: 999)))
    r.record("index", found(a.index(of: 500)))
    r.record("sum", (a as! [Int]).reduce(0, +))
}
