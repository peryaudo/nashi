// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c10_isEqual_root_numbers_other(_ r: Recorder) {
    let n = NSNumber(value: Int(3))
    r.record("float3", n.isEqual(NSNumber(value: Float(3))))
    r.record("uint8_3", n.isEqual(NSNumber(value: UInt8(3))))
    r.record("int4", n.isEqual(NSNumber(value: Int(4))))
}
