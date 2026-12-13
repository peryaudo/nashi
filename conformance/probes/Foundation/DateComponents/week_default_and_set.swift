// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_week_default_and_set(_ r: Recorder) {
    let n = NSDateComponents()
    r.record("fresh", n.week())
    n.setWeek(3)
    r.record("afterSet", n.week())
    r.record("weekOfYear", n.weekOfYear)
    r.record("weekOfMonth", n.weekOfMonth)
}
