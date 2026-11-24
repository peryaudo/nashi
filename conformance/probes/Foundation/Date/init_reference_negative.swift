// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_init_reference_negative(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: -1.25)
    r.record("sinceReference", date.timeIntervalSinceReferenceDate)
    r.record("since1970", date.timeIntervalSince1970)
}
