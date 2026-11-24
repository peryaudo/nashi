// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_since_now_distant(_ r: Recorder) {
    r.record("pastIsNegative", Date.distantPast.timeIntervalSinceNow < 0)
    r.record("futureIsPositive", Date.distantFuture.timeIntervalSinceNow > 0)
}
