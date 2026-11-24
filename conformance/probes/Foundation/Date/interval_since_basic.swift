// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_interval_since_basic(_ r: Recorder) {
    let earlier = Date(timeIntervalSinceReferenceDate: 100)
    let later = Date(timeIntervalSinceReferenceDate: 250.5)
    r.record("laterSinceEarlier", later.timeIntervalSince(earlier))
}
