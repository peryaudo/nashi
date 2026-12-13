// SPDX-License-Identifier: Apache-2.0
// Float literals of type Decimal (U17).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_init_floatliteral_values(_ r: Recorder) {
    let a: Decimal = 0.1
    let b: Decimal = 3.133
    r.record("tenth", a.description)
    r.record("b", b.description)
}
