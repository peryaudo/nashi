// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_since_reference_sub_microsecond(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 700000000.000000123)
    r.record("kept", date.timeIntervalSinceReferenceDate == 700000000.000000123)
    r.record("sinceReference", date.timeIntervalSinceReferenceDate)
}
