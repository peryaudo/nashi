// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_equality_leap_month_false_vs_nil(_ r: Recorder) {
    var a = DateComponents(month: 3)
    let b = a
    a.isLeapMonth = false
    r.record("falseVsNil", a == b)
    r.record("nilVsFalse", b == a)
}
