// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_ns_is_equal_pairs(_ r: Recorder) {
    let a = NSDateComponents(); a.year = 2024; a.month = 3
    let b = NSDateComponents(); b.year = 2024; b.month = 3
    r.record("same", a.isEqual(b))
    b.day = 1
    r.record("differs", a.isEqual(b))
    r.record("emptyPair", NSDateComponents().isEqual(NSDateComponents()))
    let f = NSDateComponents(); f.month = 3; f.year = 2024
    f.isLeapMonth = false
    r.record("leapFalseVsNever", a.isEqual(f))
    f.isLeapMonth = true
    r.record("leapTrueVsNever", a.isEqual(f))
}
