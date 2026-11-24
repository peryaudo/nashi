// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_distance_nonfinite(_ r: Recorder) {
    let zero = Date(timeIntervalSinceReferenceDate: 0)
    let endless = Date(timeIntervalSinceReferenceDate: .infinity)
    r.record("zeroToInfinity", zero.distance(to: endless))
    r.record("infinityToZero", endless.distance(to: zero))
    r.record("infinityToInfinity", endless.distance(to: endless))
    r.record("zeroToNaN", zero.distance(to: Date(timeIntervalSinceReferenceDate: .nan)))
}
