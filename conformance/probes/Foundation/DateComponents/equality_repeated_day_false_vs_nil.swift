// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_equality_repeated_day_false_vs_nil(_ r: Recorder) {
    var a = DateComponents(day: 3)
    let b = a
    a.isRepeatedDay = false
    r.record("falseVsNil", a == b)
    var c = b
    c.isRepeatedDay = true
    r.record("trueVsNil", c == b)
    r.record("trueVsFalse", c == a)
}
