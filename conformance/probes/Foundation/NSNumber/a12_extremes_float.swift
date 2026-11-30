// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a12_extremes_float(_ r: Recorder) {
    let f = NSNumber(value: Float.greatestFiniteMagnitude).floatValue
    r.record("bits", String(f.bitPattern, radix: 16))
}
