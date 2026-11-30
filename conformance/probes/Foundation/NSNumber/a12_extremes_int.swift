// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a12_extremes_int(_ r: Recorder) {
    r.record("min", String(NSNumber(value: Int.min).intValue))
    r.record("max", String(NSNumber(value: Int.max).intValue))
}
