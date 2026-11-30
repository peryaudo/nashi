// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a3_narrow_int_70000_to_16bit(_ r: Recorder) {
    let n = NSNumber(value: Int(70000))
    r.record("int16Value", String(n.int16Value))
    r.record("uint16Value", String(n.uint16Value))
}
