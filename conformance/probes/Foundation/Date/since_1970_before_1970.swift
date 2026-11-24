// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_since_1970_before_1970(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: -978307201)
    r.record("since1970", date.timeIntervalSince1970)
    r.record("isNegative", date.timeIntervalSince1970 < 0)
}
