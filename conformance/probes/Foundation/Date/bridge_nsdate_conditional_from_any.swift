// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_bridge_nsdate_conditional_from_any(_ r: Recorder) {
    let boxed: Any = Date(timeIntervalSinceReferenceDate: -3.75) as NSDate
    let back = boxed as? Date
    r.record("succeeded", back != nil)
    r.record("interval", back?.timeIntervalSinceReferenceDate ?? 0)
}
