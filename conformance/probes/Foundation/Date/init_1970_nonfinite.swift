// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_init_1970_nonfinite(_ r: Recorder) {
    r.record("nan", Date(timeIntervalSince1970: .nan).timeIntervalSinceReferenceDate)
    r.record("infinity", Date(timeIntervalSince1970: .infinity).timeIntervalSinceReferenceDate)
    r.record("negativeInfinity", Date(timeIntervalSince1970: -.infinity).timeIntervalSince1970)
}
