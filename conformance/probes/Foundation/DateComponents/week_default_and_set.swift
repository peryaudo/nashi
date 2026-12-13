// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_week_default_and_set(_ r: Recorder) {
    let n = NSDateComponents()
    r.record("fresh", n.weekOfYear)
    n.weekOfYear = 3
    r.record("afterSet", n.weekOfYear)
    r.record("weekOfMonth", n.weekOfMonth)
}
