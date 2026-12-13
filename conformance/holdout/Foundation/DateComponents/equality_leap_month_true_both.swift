// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_equality_leap_month_true_both(_ r: Recorder) {
    var a = DateComponents(year: 5)
    var b = a
    a.isLeapMonth = true
    b.isLeapMonth = true
    r.record("equal", a == b)
    r.record("hashEqual", a.hashValue == b.hashValue)
}
