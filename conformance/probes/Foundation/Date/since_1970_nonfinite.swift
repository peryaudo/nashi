// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_since_1970_nonfinite(_ r: Recorder) {
    r.record("nan", Date(timeIntervalSinceReferenceDate: .nan).timeIntervalSince1970)
    r.record("infinity", Date(timeIntervalSinceReferenceDate: .infinity).timeIntervalSince1970)
    r.record("negativeInfinity", Date(timeIntervalSinceReferenceDate: -.infinity).timeIntervalSince1970)
}
