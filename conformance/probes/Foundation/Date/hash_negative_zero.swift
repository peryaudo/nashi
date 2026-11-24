// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_hash_negative_zero(_ r: Recorder) {
    let negative = Date(timeIntervalSinceReferenceDate: -0.0)
    let positive = Date(timeIntervalSinceReferenceDate: 0.0)
    r.record("equal", negative == positive)
    r.record("sameHash", negative.hashValue == positive.hashValue)
}
