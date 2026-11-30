// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a5_fraction_two_and_half(_ r: Recorder) {
    let n = NSNumber(value: Double(2.5))
    r.record("intValue", String(n.intValue))
    r.record("int8Value", String(n.int8Value))
    r.record("uintValue", String(n.uintValue))
}
