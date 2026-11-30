// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a5_quarter_boolValue(_ r: Recorder) {
    let n = NSNumber(value: Double(0.25))
    r.record("boolValue", n.boolValue)
    r.record("intValue", String(n.intValue))
}
