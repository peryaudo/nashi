// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a5_negative_zero_boolValue(_ r: Recorder) {
    let n = NSNumber(value: Double(-0.0))
    r.record("boolValue", n.boolValue)
}
