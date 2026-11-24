// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_distance_self(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: -42.5)
    let distance = date.distance(to: date)
    r.record("distance", distance)
    r.record("signIsMinus", distance.sign == .minus)
}
