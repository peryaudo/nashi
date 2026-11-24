// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_greater_equal_values(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 5.5)
    r.record("greaterThanItself", date > date)
    r.record("greaterThanEqualCopy", date > Date(timeIntervalSinceReferenceDate: 5.5))
}
