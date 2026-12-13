// SPDX-License-Identifier: Apache-2.0
// init?(rawValue:) of the rounding modes, inside and outside the domain (U12).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_roundingmode_init_rawValue(_ r: Recorder) {
    for raw in 0...6 {
        let mode = NSDecimalNumber.RoundingMode(rawValue: UInt(raw))
        r.record("raw\(raw)", mode.map { Int($0.rawValue) })
    }
    r.record("max", NSDecimalNumber.RoundingMode(rawValue: UInt.max).map { $0.rawValue == 0 })
}
