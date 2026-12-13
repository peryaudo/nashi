// SPDX-License-Identifier: Apache-2.0
// Integer and float literals of other values.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_h_init_literals(_ r: Recorder) {
    let a: Decimal = -250
    let b: Decimal = 9.99
    let c: Decimal = -0.000001
    let d: Decimal = 4503599627370497.5
    r.record("a", a.description)
    r.record("b", b.description)
    r.record("c", c.description)
    r.record("d", d.description)
    r.record("direct_integer", Decimal(integerLiteral: 7000).description)
    r.record("direct_float", Decimal(floatLiteral: 0.3).description)
}
