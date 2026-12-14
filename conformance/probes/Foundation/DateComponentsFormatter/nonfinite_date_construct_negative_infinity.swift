// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_nonfinite_date_construct_negative_infinity(_ r: Recorder) {
    let nonfinite = Date(timeIntervalSinceReferenceDate: -.infinity)
    r.record("result", !nonfinite.timeIntervalSinceReferenceDate.isFinite)
}
