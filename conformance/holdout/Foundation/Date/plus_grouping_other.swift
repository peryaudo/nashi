// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_plus_grouping_other(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 0.7)
    let stepwise = (date + 0.2) + 0.1
    let grouped = date + (0.2 + 0.1)
    r.record("equal", stepwise == grouped)
    r.record("stepwiseIsArithmetic", stepwise.timeIntervalSinceReferenceDate == (0.7 + 0.2) + 0.1)
    r.record("groupedIsArithmetic", grouped.timeIntervalSinceReferenceDate == 0.7 + (0.2 + 0.1))
}
