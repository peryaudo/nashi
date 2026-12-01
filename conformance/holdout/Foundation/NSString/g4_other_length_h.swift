// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g4_other_length_h(_ r: Recorder) {
    let a = NSRange(location: 7, length: 1)
    let b = NSRange(location: 7, length: 2)
    r.record("NSEqualRanges", NSEqualRanges(a, b))
    r.record("operator", a == b)
}
