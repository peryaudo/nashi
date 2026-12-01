// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g4_other_location(_ r: Recorder) {
    let a = NSRange(location: 3, length: 4)
    let b = NSRange(location: 2, length: 4)
    r.record("NSEqualRanges", NSEqualRanges(a, b))
    r.record("operator", a == b)
}
