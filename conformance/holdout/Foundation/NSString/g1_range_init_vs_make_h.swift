// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g1_range_init_vs_make_h(_ r: Recorder) {
    let a = NSRange(location: 9, length: 2)
    let b = NSMakeRange(9, 2)
    r.record("fields", [a.location, a.length, b.location, b.length])
    r.record("NSEqualRanges", NSEqualRanges(a, b))
    r.record("operator", a == b)
}
