// SPDX-License-Identifier: Apache-2.0
// init(_:) of ordinary Int, Int8 and Int16 values.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_init_int_values(_ r: Recorder) {
    let a: Int = -42
    r.record("a", Decimal(a).description)
    let b: Int8 = 100
    r.record("b", Decimal(b).description)
    let c: Int16 = -30000
    r.record("c", Decimal(c).description)
}
