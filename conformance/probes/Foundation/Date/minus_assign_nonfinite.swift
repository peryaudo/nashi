// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_minus_assign_nonfinite(_ r: Recorder) {
    var endless = Date(timeIntervalSinceReferenceDate: 100)
    endless -= Double.infinity
    r.record("infinity", endless.timeIntervalSinceReferenceDate)
    var undefined = Date(timeIntervalSinceReferenceDate: 100)
    undefined -= Double.nan
    r.record("nan", undefined.timeIntervalSinceReferenceDate)
}
