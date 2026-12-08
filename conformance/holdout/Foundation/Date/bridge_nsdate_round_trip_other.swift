// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_bridge_nsdate_round_trip_other(_ r: Recorder) {
    let back = (Date(timeIntervalSince1970: -86_400.125) as NSDate) as Date
    r.record("since1970", back.timeIntervalSince1970)
    let boxed: Any = Date(timeIntervalSinceReferenceDate: 42.0625) as NSDate
    r.record("fromAny", (boxed as? Date)?.timeIntervalSinceReferenceDate ?? 0)
}
