// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x13_intersection_symmetric_h(_ r: Recorder) {
    let a = NSRange(location: 4, length: 6)
    let b = NSRange(location: 1, length: 5)
    r.record("equal", NSEqualRanges(NSIntersectionRange(a, b), NSIntersectionRange(b, a)))
}
