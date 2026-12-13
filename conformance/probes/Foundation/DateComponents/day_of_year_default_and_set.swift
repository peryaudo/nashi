// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_day_of_year_default_and_set(_ r: Recorder) {
    var c = DateComponents()
    r.record("default", c.dayOfYear)
    c.dayOfYear = 60
    r.record("set", c.dayOfYear)
    c.dayOfYear = nil
    r.record("cleared", c.dayOfYear)
}
