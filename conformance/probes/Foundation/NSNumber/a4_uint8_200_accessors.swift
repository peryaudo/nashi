// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a4_uint8_200_accessors(_ r: Recorder) {
    let n = NSNumber(value: UInt8(200))
    r.record("int8Value", String(n.int8Value))
    r.record("intValue", String(n.intValue))
}
