// SPDX-License-Identifier: Apache-2.0
// The extremes of the signed types (U16).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_init_int_extremes(_ r: Recorder) {
    let int_min: Int = Int.min
    r.record("int_min", Decimal(int_min).description)
    let int_max: Int = Int.max
    r.record("int_max", Decimal(int_max).description)
    let int8_min: Int8 = Int8.min
    r.record("int8_min", Decimal(int8_min).description)
    let int16_min: Int16 = Int16.min
    r.record("int16_min", Decimal(int16_min).description)
    let int32_min: Int32 = Int32.min
    r.record("int32_min", Decimal(int32_min).description)
    let int64_min: Int64 = Int64.min
    r.record("int64_min", Decimal(int64_min).description)
}
