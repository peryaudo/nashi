// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_init_1970_zero(_ r: Recorder) {
    let date = Date(timeIntervalSince1970: 0)
    r.record("sinceReference", date.timeIntervalSinceReferenceDate)
    r.record("since1970", date.timeIntervalSince1970)
}
