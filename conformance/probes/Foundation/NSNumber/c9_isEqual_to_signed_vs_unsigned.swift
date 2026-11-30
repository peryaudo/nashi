// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c9_isEqual_to_signed_vs_unsigned(_ r: Recorder) {
    let a0 = NSNumber(value: Int64(-1))
    let b0 = NSNumber(value: UInt64.max)
    r.record("int64_minus1_vs_uint64_max", [a0.isEqual(to: b0), b0.isEqual(to: a0)])
    let a1 = NSNumber(value: Int(-1))
    let b1 = NSNumber(value: UInt(1))
    r.record("int_minus1_vs_uint_1", [a1.isEqual(to: b1), b1.isEqual(to: a1)])
    let a2 = NSNumber(value: Int64.max)
    let b2 = NSNumber(value: UInt64(Int64.max) + 1)
    r.record("int64_max_vs_uint64_two_pow63", [a2.isEqual(to: b2), b2.isEqual(to: a2)])
    let a3 = NSNumber(value: Int8(-1))
    let b3 = NSNumber(value: UInt8(255))
    r.record("int8_minus1_vs_uint8_255", [a3.isEqual(to: b3), b3.isEqual(to: a3)])
    let a4 = NSNumber(value: Int32(-1))
    let b4 = NSNumber(value: UInt32.max)
    r.record("int32_minus1_vs_uint32_max", [a4.isEqual(to: b4), b4.isEqual(to: a4)])
}
