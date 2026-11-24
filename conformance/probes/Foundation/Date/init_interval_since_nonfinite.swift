// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_init_interval_since_nonfinite(_ r: Recorder) {
    let zero = Date(timeIntervalSinceReferenceDate: 0)
    let endless = Date(timeIntervalSinceReferenceDate: -.infinity)
    r.record("infinity", Date(timeInterval: .infinity, since: zero).timeIntervalSinceReferenceDate)
    r.record("nan", Date(timeInterval: .nan, since: zero).timeIntervalSinceReferenceDate)
    r.record("infinitySinceNegativeInfinity", Date(timeInterval: .infinity, since: endless).timeIntervalSinceReferenceDate)
}
