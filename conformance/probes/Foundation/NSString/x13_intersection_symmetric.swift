// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x13_intersection_symmetric(_ r: Recorder) {
    let a = NSRange(location: 0, length: 5)
    let b = NSRange(location: 3, length: 5)
    r.record("equal", NSEqualRanges(NSIntersectionRange(a, b), NSIntersectionRange(b, a)))
}
