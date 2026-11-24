// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_since_now_nonfinite(_ r: Recorder) {
    r.record("nan", Date(timeIntervalSinceReferenceDate: .nan).timeIntervalSinceNow)
    r.record("infinity", Date(timeIntervalSinceReferenceDate: .infinity).timeIntervalSinceNow)
    r.record("negativeInfinity", Date(timeIntervalSinceReferenceDate: -.infinity).timeIntervalSinceNow)
}
