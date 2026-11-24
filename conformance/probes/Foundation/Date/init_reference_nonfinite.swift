// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_init_reference_nonfinite(_ r: Recorder) {
    r.record("nan", Date(timeIntervalSinceReferenceDate: .nan).timeIntervalSinceReferenceDate)
    r.record("infinity", Date(timeIntervalSinceReferenceDate: .infinity).timeIntervalSinceReferenceDate)
    r.record("negativeInfinity", Date(timeIntervalSinceReferenceDate: -.infinity).timeIntervalSinceReferenceDate)
}
