// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_minus_assign_basic(_ r: Recorder) {
    var date = Date(timeIntervalSinceReferenceDate: 100)
    date -= 60
    r.record("sinceReference", date.timeIntervalSinceReferenceDate)
    date -= -200.25
    r.record("afterNegative", date.timeIntervalSinceReferenceDate)
}
