// SPDX-License-Identifier: Apache-2.0
// init(_:) of ordinary unsigned values.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_init_uint_values(_ r: Recorder) {
    let a: UInt = 7
    r.record("a", Decimal(a).description)
    let b: UInt8 = 200
    r.record("b", Decimal(b).description)
    let c: UInt16 = 50000
    r.record("c", Decimal(c).description)
    let d: UInt32 = 3000000000
    r.record("d", Decimal(d).description)
    let e: UInt64 = 10000000000000000000
    r.record("e", Decimal(e).description)
}
