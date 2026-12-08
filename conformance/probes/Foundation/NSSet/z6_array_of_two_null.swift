// SPDX-License-Identifier: Apache-2.0
// Z6: an NSArray of two NSNull(): count and whether its two elements are one object.
import Foundation
import ProbeKit

/// Whether two values are one object.
private func same(_ a: Any?, _ b: Any?) -> Bool {
    guard let a, let b else { return false }
    return (a as AnyObject) === (b as AnyObject)
}

func probe_Foundation_NSSet_z6_array_of_two_null(_ r: Recorder) {
    let a = NSArray(array: [NSNull(), NSNull()])
    r.record("count", a.count)
    r.record("identical", same(a.object(at: 0), a.object(at: 1)))
}
