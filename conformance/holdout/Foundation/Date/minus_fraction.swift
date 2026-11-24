// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_minus_fraction(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 0.9)
    r.record("isDifference", (date - 0.2).timeIntervalSinceReferenceDate == 0.9 - 0.2)
    r.record("backIsArithmetic", ((date + 0.2) - 0.2).timeIntervalSinceReferenceDate == (0.9 + 0.2) - 0.2)
    r.record("sinceReference", (date - 100.5).timeIntervalSinceReferenceDate)
    r.record("nan", (date - Double.nan).timeIntervalSinceReferenceDate)
}
