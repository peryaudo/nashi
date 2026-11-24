// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_interval_since_negative(_ r: Recorder) {
    let earlier = Date(timeIntervalSinceReferenceDate: 100)
    let later = Date(timeIntervalSinceReferenceDate: 250.5)
    r.record("earlierSinceLater", earlier.timeIntervalSince(later))
}
