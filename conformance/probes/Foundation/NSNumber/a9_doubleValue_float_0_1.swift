// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a9_doubleValue_float_0_1(_ r: Recorder) {
    let n = NSNumber(value: Float(0.1))
    r.record("doubleValue", String(n.doubleValue))
    r.record("bits", String(n.doubleValue.bitPattern, radix: 16))
}
