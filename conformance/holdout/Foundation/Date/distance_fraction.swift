// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_distance_fraction(_ r: Recorder) {
    let a = Date(timeIntervalSinceReferenceDate: 0.2)
    let b = Date(timeIntervalSinceReferenceDate: 0.9)
    r.record("distance", a.distance(to: b))
    r.record("sameAsOtherSinceSelf", a.distance(to: b) == b.timeIntervalSince(a))
    r.record("reachesOther", a.advanced(by: a.distance(to: b)) == b)
}
