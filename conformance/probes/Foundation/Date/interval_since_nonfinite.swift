// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_interval_since_nonfinite(_ r: Recorder) {
    let zero = Date(timeIntervalSinceReferenceDate: 0)
    let endless = Date(timeIntervalSinceReferenceDate: .infinity)
    let undefined = Date(timeIntervalSinceReferenceDate: .nan)
    r.record("infinitySinceZero", endless.timeIntervalSince(zero))
    r.record("zeroSinceInfinity", zero.timeIntervalSince(endless))
    r.record("infinitySinceInfinity", endless.timeIntervalSince(endless))
    r.record("nanSinceZero", undefined.timeIntervalSince(zero))
}
