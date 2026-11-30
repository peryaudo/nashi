// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a12_extremes_float_least(_ r: Recorder) {
    let f = NSNumber(value: Float.leastNonzeroMagnitude).floatValue
    r.record("bits", String(f.bitPattern, radix: 16))
}
