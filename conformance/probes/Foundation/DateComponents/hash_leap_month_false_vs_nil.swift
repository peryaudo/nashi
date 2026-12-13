// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_hash_leap_month_false_vs_nil(_ r: Recorder) {
    var a = DateComponents(month: 3)
    let b = a
    a.isLeapMonth = false
    r.record("equal", a == b)
    r.record("hashEqual", a.hashValue == b.hashValue)
    r.record("setCount", Set([a, b]).count)
}
