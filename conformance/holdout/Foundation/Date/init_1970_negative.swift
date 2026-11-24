// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_init_1970_negative(_ r: Recorder) {
    let date = Date(timeIntervalSince1970: -86400)
    r.record("sinceReference", date.timeIntervalSinceReferenceDate)
    r.record("since1970", date.timeIntervalSince1970)
}
