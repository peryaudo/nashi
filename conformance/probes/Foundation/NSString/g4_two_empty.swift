// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g4_two_empty(_ r: Recorder) {
    let a = NSRange(location: 1, length: 0)
    let b = NSRange(location: 5, length: 0)
    r.record("NSEqualRanges", NSEqualRanges(a, b))
    r.record("operator", a == b)
}
