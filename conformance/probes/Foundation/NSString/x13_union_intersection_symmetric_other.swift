// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x13_union_intersection_symmetric_other(_ r: Recorder) {
    let a = NSRange(location: 2, length: 10)
    let b = NSRange(location: 8, length: 1)
    r.record("union_symmetric", NSEqualRanges(NSUnionRange(a, b), NSUnionRange(b, a)))
    r.record("intersection_symmetric", NSEqualRanges(NSIntersectionRange(a, b), NSIntersectionRange(b, a)))
}
