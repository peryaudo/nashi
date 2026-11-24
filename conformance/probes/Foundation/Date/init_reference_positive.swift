// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_init_reference_positive(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 86400.5)
    r.record("sinceReference", date.timeIntervalSinceReferenceDate)
    r.record("since1970", date.timeIntervalSince1970)
}
