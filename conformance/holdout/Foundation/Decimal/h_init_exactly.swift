// SPDX-License-Identifier: Apache-2.0
// init?(exactly:) with other values.
import Foundation
import ProbeKit

private func text(_ x: Decimal?) -> String? { x.map { $0.description } }

func probe_Foundation_Decimal_h_init_exactly(_ r: Recorder) {
    let a: Int16 = 300
    let b: UInt64 = 9999999999999999999
    let c: Int128 = -170141183460469231731687303715884105727
    let d: UInt128 = 100000000000000000000000000000000000000
    r.record("a", text(Decimal(exactly: a)))
    r.record("b", text(Decimal(exactly: b)))
    r.record("c", text(Decimal(exactly: c)))
    r.record("d", text(Decimal(exactly: d)))
}
