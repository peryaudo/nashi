// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a12_extremes_int64(_ r: Recorder) {
    r.record("min", String(NSNumber(value: Int64.min).int64Value))
    r.record("max", String(NSNumber(value: Int64.max).int64Value))
}
