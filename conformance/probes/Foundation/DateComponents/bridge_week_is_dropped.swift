// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_bridge_week_is_dropped(_ r: Recorder) {
    let n = NSDateComponents()
    n.setWeek(4)
    let c = n as DateComponents
    let back = c as NSDateComponents
    r.record("week", back.week())
    r.record("undefined", back.week() == NSDateComponentUndefined)
}
