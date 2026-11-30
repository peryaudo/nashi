// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a3_narrow_int_1000_to_8bit(_ r: Recorder) {
    let n = NSNumber(value: Int(1000))
    r.record("int8Value", String(n.int8Value))
    r.record("uint8Value", String(n.uint8Value))
}
