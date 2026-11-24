// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_greater_nan(_ r: Recorder) {
    let undefined = Date(timeIntervalSinceReferenceDate: .nan)
    let date = Date(timeIntervalSinceReferenceDate: 0)
    r.record("nanGreaterThanNumber", undefined > date)
    r.record("numberGreaterThanNaN", date > undefined)
    r.record("nanGreaterThanNaN", undefined > undefined)
}
