// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_between_1970_matches_dates(_ r: Recorder) {
    let epoch = Date(timeIntervalSince1970: 0)
    let reference = Date(timeIntervalSinceReferenceDate: 0)
    r.record("epochIsNegatedConstant", epoch.timeIntervalSinceReferenceDate == -Date.timeIntervalBetween1970AndReferenceDate)
    r.record("referenceIsConstant", reference.timeIntervalSince1970 == Date.timeIntervalBetween1970AndReferenceDate)
    r.record("spanIsConstant", reference.timeIntervalSince(epoch) == Date.timeIntervalBetween1970AndReferenceDate)
}
