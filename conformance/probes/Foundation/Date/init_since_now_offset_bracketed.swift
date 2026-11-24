// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_init_since_now_offset_bracketed(_ r: Recorder) {
    let before = Date.timeIntervalSinceReferenceDate
    let later = Date(timeIntervalSinceNow: 3600)
    let earlier = Date(timeIntervalSinceNow: -3600)
    let after = Date.timeIntervalSinceReferenceDate
    r.record("laterNotBefore", later.timeIntervalSinceReferenceDate >= before + 3600)
    r.record("laterNotAfter", later.timeIntervalSinceReferenceDate <= after + 3600)
    r.record("earlierNotBefore", earlier.timeIntervalSinceReferenceDate >= before - 3600)
    r.record("earlierNotAfter", earlier.timeIntervalSinceReferenceDate <= after - 3600)
}
