// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a10_doubleValue_int64_extremes(_ r: Recorder) {
    r.record("max", String(NSNumber(value: Int64.max).doubleValue))
    r.record("min", String(NSNumber(value: Int64.min).doubleValue))
}
