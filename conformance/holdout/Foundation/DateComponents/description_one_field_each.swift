// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_description_one_field_each(_ r: Recorder) {
    r.record("hour", DateComponents(hour: 5).description)
    r.record("weekday", DateComponents(weekday: 2).description)
    r.record("nanosecond", DateComponents(nanosecond: 12).description)
}
