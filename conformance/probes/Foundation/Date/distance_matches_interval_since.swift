// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_distance_matches_interval_since(_ r: Recorder) {
    let a = Date(timeIntervalSinceReferenceDate: 0.1)
    let b = Date(timeIntervalSinceReferenceDate: 0.7)
    r.record("sameAsOtherSinceSelf", a.distance(to: b) == b.timeIntervalSince(a))
    r.record("negatedSelfSinceOther", a.distance(to: b) == -a.timeIntervalSince(b))
}
