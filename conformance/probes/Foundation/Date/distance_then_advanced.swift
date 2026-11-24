// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_distance_then_advanced(_ r: Recorder) {
    let a = Date(timeIntervalSinceReferenceDate: 1000)
    let b = Date(timeIntervalSinceReferenceDate: 4321)
    r.record("reachesOther", a.advanced(by: a.distance(to: b)) == b)
    r.record("fractionReachesOther", Date(timeIntervalSinceReferenceDate: 0.1).advanced(by: Date(timeIntervalSinceReferenceDate: 0.1).distance(to: Date(timeIntervalSinceReferenceDate: 0.7))) == Date(timeIntervalSinceReferenceDate: 0.7))
}
