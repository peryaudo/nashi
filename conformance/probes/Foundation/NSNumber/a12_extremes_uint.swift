// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a12_extremes_uint(_ r: Recorder) {
    r.record("min", String(NSNumber(value: UInt.min).uintValue))
    r.record("max", String(NSNumber(value: UInt.max).uintValue))
}
