// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_advanced_zero(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 31.5)
    r.record("equalsReceiver", date.advanced(by: 0) == date)
    r.record("negativeZeroEqualsReceiver", date.advanced(by: -0.0) == date)
}
