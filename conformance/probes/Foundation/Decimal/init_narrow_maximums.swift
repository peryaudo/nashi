// SPDX-License-Identifier: Apache-2.0
// The maximums of the narrow signed types and the zero of unsigned ones.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_init_narrow_maximums(_ r: Recorder) {
    let int8_max: Int8 = Int8.max
    r.record("int8_max", Decimal(int8_max).description)
    let int16_max: Int16 = Int16.max
    r.record("int16_max", Decimal(int16_max).description)
    let int32_max: Int32 = Int32.max
    r.record("int32_max", Decimal(int32_max).description)
    let int64_max: Int64 = Int64.max
    r.record("int64_max", Decimal(int64_max).description)
    let uint8_zero: UInt8 = 0
    r.record("uint8_zero", Decimal(uint8_zero).description)
    let uint_zero: UInt = 0
    r.record("uint_zero", Decimal(uint_zero).description)
}
