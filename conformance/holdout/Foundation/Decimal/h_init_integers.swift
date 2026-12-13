// SPDX-License-Identifier: Apache-2.0
// Integer initializers with other values.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_h_init_integers(_ r: Recorder) {
    let a: Int = 123456789
    let b: Int8 = -100
    let c: Int16 = 32000
    let d: Int32 = -2000000000
    let e: Int64 = 9223372036854775000
    let f: UInt = 18446744073709551000
    let g: UInt8 = 128
    let h: UInt16 = 40000
    let i: UInt32 = 4000000000
    let j: UInt64 = 9223372036854775809
    r.record("values", [Decimal(a).description, Decimal(b).description, Decimal(c).description, Decimal(d).description, Decimal(e).description,
                        Decimal(f).description, Decimal(g).description, Decimal(h).description, Decimal(i).description, Decimal(j).description])
}
