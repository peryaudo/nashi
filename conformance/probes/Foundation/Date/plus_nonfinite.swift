// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_plus_nonfinite(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 100)
    let endless = Date(timeIntervalSinceReferenceDate: -.infinity)
    r.record("infinity", (date + Double.infinity).timeIntervalSinceReferenceDate)
    r.record("nan", (date + Double.nan).timeIntervalSinceReferenceDate)
    r.record("negativeInfinityPlusInfinity", (endless + Double.infinity).timeIntervalSinceReferenceDate)
}
