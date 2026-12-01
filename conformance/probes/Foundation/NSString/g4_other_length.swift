// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g4_other_length(_ r: Recorder) {
    let a = NSRange(location: 3, length: 4)
    let b = NSRange(location: 3, length: 5)
    r.record("NSEqualRanges", NSEqualRanges(a, b))
    r.record("operator", a == b)
}
