// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a12_extremes_int16_near(_ r: Recorder) {
    r.record("min", String(NSNumber(value: Int16.min + 1).int16Value))
    r.record("max", String(NSNumber(value: Int16.max - 1).int16Value))
}
