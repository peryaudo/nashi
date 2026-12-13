// SPDX-License-Identifier: Apache-2.0
// A float literal with more digits than a Double holds (U17).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_init_floatliteral_many_digits(_ r: Recorder) {
    let a: Decimal = 0.12345678901234567890123456789
    let b: Decimal = 12345678901234567890.5
    r.record("a", a.description)
    r.record("b", b.description)
    r.record("special", Decimal(floatLiteral: Double.nan).isNaN)
}
