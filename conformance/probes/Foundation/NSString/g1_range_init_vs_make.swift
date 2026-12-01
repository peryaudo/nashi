// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g1_range_init_vs_make(_ r: Recorder) {
    let a = NSRange(location: 3, length: 4)
    let b = NSMakeRange(3, 4)
    r.record("fields", [a.location, a.length, b.location, b.length])
    r.record("NSEqualRanges", NSEqualRanges(a, b))
    r.record("operator", a == b)
}
