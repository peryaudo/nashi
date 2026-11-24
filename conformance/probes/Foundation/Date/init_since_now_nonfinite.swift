// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_init_since_now_nonfinite(_ r: Recorder) {
    r.record("nan", Date(timeIntervalSinceNow: .nan).timeIntervalSinceReferenceDate)
    r.record("infinity", Date(timeIntervalSinceNow: .infinity).timeIntervalSinceReferenceDate)
    r.record("negativeInfinity", Date(timeIntervalSinceNow: -.infinity).timeIntervalSinceReferenceDate)
}
