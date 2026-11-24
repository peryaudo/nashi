// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_advanced_nonfinite(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 100)
    r.record("infinity", date.advanced(by: .infinity).timeIntervalSinceReferenceDate)
    r.record("negativeInfinity", date.advanced(by: -.infinity).timeIntervalSinceReferenceDate)
    r.record("nan", date.advanced(by: .nan).timeIntervalSinceReferenceDate)
}
