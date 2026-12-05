// SPDX-License-Identifier: Apache-2.0
// B11: 600 Ints cast to NSArray: count, object(at: 599), index(of: 123), and the sum back as [Int].
import Foundation
import ProbeKit

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

/// A search result, or nil when it is NSNotFound.
private func found(_ i: Int) -> Int? { i == NSNotFound ? nil : i }

func probe_Foundation_NSArray_b11_large_other(_ r: Recorder) {
    let a = Array(1...600) as NSArray
    r.record("count", a.count)
    r.record("last", int(a.object(at: 599)))
    r.record("index", found(a.index(of: 123)))
    r.record("sum", (a as! [Int]).reduce(0, +))
}
