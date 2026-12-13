// SPDX-License-Identifier: Apache-2.0
// Cases and both spellings of the rounding mode compare equal.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_roundingmode_equality(_ r: Recorder) {
    let a: Decimal.RoundingMode = .bankers
    let b: NSDecimalNumber.RoundingMode = .bankers
    r.record("same", a == b)
    r.record("plain_down", NSDecimalNumber.RoundingMode.plain == .down)
    r.record("up", NSDecimalNumber.RoundingMode(rawValue: NSDecimalNumber.RoundingMode.up.rawValue) == .up)
}
