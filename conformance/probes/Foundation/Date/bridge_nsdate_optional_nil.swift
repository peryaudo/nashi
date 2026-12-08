// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_bridge_nsdate_optional_nil(_ r: Recorder) {
    let none: NSDate? = nil
    let back = none as Date?
    r.record("isNil", back == nil)
    let some: NSDate? = Date(timeIntervalSinceReferenceDate: 7) as NSDate
    r.record("someInterval", (some as Date?)?.timeIntervalSinceReferenceDate ?? -1)
}
