// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_since_1970_large(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 1e15)
    r.record("since1970", date.timeIntervalSince1970)
    r.record("isSum", date.timeIntervalSince1970 == 1e15 + 978307200.0)
    r.record("beforeReference", Date(timeIntervalSinceReferenceDate: -978307500).timeIntervalSince1970)
}
