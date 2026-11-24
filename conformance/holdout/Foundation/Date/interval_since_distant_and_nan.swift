// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_interval_since_distant_and_nan(_ r: Recorder) {
    let reference = Date(timeIntervalSinceReferenceDate: 0)
    r.record("futureSinceReference", Date.distantFuture.timeIntervalSince(reference))
    r.record("referenceSincePast", reference.timeIntervalSince(Date.distantPast))
    r.record("zeroSinceNaN", reference.timeIntervalSince(Date(timeIntervalSinceReferenceDate: .nan)))
    r.record("negativeInfinitySinceInfinity", Date(timeIntervalSinceReferenceDate: -.infinity).timeIntervalSince(Date(timeIntervalSinceReferenceDate: .infinity)))
}
