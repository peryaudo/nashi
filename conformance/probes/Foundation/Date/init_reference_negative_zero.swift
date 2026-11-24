// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_init_reference_negative_zero(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: -0.0)
    r.record("signIsMinus", date.timeIntervalSinceReferenceDate.sign == .minus)
    r.record("isZero", date.timeIntervalSinceReferenceDate == 0)
}
