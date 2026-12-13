// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_description_leap_month_false(_ r: Recorder) {
    var c = DateComponents()
    c.isLeapMonth = false
    r.record("description", c.description)
}
