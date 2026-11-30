// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a4_uint16_40000_accessors(_ r: Recorder) {
    let n = NSNumber(value: UInt16(40000))
    r.record("int16Value", String(n.int16Value))
    r.record("intValue", String(n.intValue))
}
