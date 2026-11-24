// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_init_reference_large_negative(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: -5e10)
    r.record("sinceReference", date.timeIntervalSinceReferenceDate)
    r.record("since1970", date.timeIntervalSince1970)
    r.record("negativeInfinity", Date(timeIntervalSinceReferenceDate: -.infinity).timeIntervalSince1970)
}
