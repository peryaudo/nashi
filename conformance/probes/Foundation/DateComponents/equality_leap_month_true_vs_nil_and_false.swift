// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_equality_leap_month_true_vs_nil_and_false(_ r: Recorder) {
    var t = DateComponents(month: 3)
    t.isLeapMonth = true
    var f = t
    f.isLeapMonth = false
    r.record("trueVsNil", t == DateComponents(month: 3))
    r.record("trueVsFalse", t == f)
    r.record("trueVsTrue", t == t)
}
