// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_since_now_offset_sign(_ r: Recorder) {
    r.record("laterIsPositive", Date(timeIntervalSinceNow: 100000).timeIntervalSinceNow > 0)
    r.record("earlierIsNegative", Date(timeIntervalSinceNow: -100000).timeIntervalSinceNow < 0)
}
