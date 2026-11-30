// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a12_extremes_uint64(_ r: Recorder) {
    r.record("min", String(NSNumber(value: UInt64.min).uint64Value))
    r.record("max", String(NSNumber(value: UInt64.max).uint64Value))
}
