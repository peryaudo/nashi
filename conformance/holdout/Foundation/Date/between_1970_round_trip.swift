// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_between_1970_round_trip(_ r: Recorder) {
    let offset = Date.timeIntervalBetween1970AndReferenceDate
    r.record("fromConstant", Date(timeIntervalSince1970: offset).timeIntervalSinceReferenceDate)
    r.record("fromNegatedConstant", Date(timeIntervalSinceReferenceDate: -offset).timeIntervalSince1970)
    r.record("years", offset / 86400 / 365.25)
}
