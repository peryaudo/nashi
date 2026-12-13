// SPDX-License-Identifier: Apache-2.0
// The extremes of the unsigned types (U16).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_init_uint_extremes(_ r: Recorder) {
    let uint_max: UInt = UInt.max
    r.record("uint_max", Decimal(uint_max).description)
    let uint8_max: UInt8 = UInt8.max
    r.record("uint8_max", Decimal(uint8_max).description)
    let uint16_max: UInt16 = UInt16.max
    r.record("uint16_max", Decimal(uint16_max).description)
    let uint32_max: UInt32 = UInt32.max
    r.record("uint32_max", Decimal(uint32_max).description)
    let uint64_max: UInt64 = UInt64.max
    r.record("uint64_max", Decimal(uint64_max).description)
}
