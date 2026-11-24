// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_init_since_now_ordering(_ r: Recorder) {
    let earlier = Date(timeIntervalSinceNow: -10)
    let now = Date()
    let later = Date(timeIntervalSinceNow: 10)
    r.record("earlierBeforeNow", earlier < now)
    r.record("nowBeforeLater", now < later)
}
