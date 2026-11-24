// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_less_nan(_ r: Recorder) {
    let undefined = Date(timeIntervalSinceReferenceDate: .nan)
    let date = Date(timeIntervalSinceReferenceDate: 0)
    r.record("nanLessThanNumber", undefined < date)
    r.record("numberLessThanNaN", date < undefined)
    r.record("nanLessThanNaN", undefined < undefined)
}
