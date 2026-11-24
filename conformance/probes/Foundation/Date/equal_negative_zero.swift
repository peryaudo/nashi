// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_equal_negative_zero(_ r: Recorder) {
    r.record("equal", Date(timeIntervalSinceReferenceDate: -0.0) == Date(timeIntervalSinceReferenceDate: 0.0))
}
