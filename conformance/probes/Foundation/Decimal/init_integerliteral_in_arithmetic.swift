// SPDX-License-Identifier: Apache-2.0
// Integer literals as operands of Decimal arithmetic.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_init_integerliteral_in_arithmetic(_ r: Recorder) {
    let x: Decimal = 10
    r.record("value", (x / 4 + 3).description)
    let xs: [Decimal] = [1, 2, 3]
    r.record("array", xs.map { $0.description })
}
