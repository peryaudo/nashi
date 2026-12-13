// SPDX-License-Identifier: Apache-2.0
// Negative float and integer literals of type Decimal.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_init_floatliteral_negative(_ r: Recorder) {
    let a: Decimal = -2.5
    let b: Decimal = -0.001
    let c: Decimal = -7
    r.record("a", a.description)
    r.record("b", b.description)
    r.record("c", c.description)
}
