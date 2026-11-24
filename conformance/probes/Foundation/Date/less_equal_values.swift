// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_less_equal_values(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 5.5)
    r.record("lessThanItself", date < date)
    r.record("lessThanEqualCopy", date < Date(timeIntervalSinceReferenceDate: 5.5))
}
