// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_advanced_then_distance(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 0.7)
    let moved = date.advanced(by: 0.2)
    r.record("distanceBack", moved.distance(to: date))
    r.record("distanceBackIsNegatedStep", moved.distance(to: date) == -0.2)
    r.record("distanceBackIsArithmetic", moved.distance(to: date) == 0.7 - (0.7 + 0.2))
    r.record("receiver", date.timeIntervalSinceReferenceDate)
    r.record("zeroStepEqualsReceiver", date.advanced(by: 0) == date)
}
