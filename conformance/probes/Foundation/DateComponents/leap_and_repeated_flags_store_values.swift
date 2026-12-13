// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_leap_and_repeated_flags_store_values(_ r: Recorder) {
    var c = DateComponents()
    c.isLeapMonth = false
    c.isRepeatedDay = false
    r.record("leapFalse", c.isLeapMonth)
    r.record("repeatedFalse", c.isRepeatedDay)
    c.isLeapMonth = true
    c.isRepeatedDay = true
    r.record("leapTrue", c.isLeapMonth)
    r.record("repeatedTrue", c.isRepeatedDay)
    c.isLeapMonth = nil
    c.isRepeatedDay = nil
    r.record("leapNil", c.isLeapMonth)
    r.record("repeatedNil", c.isRepeatedDay)
}
