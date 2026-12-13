// SPDX-License-Identifier: Apache-2.0
// Arithmetic starting from init().
import Foundation
import ProbeKit

func probe_Foundation_Decimal_init_empty_accumulates(_ r: Recorder) {
    var x = Decimal()
    for i in 1...10 { x += Decimal(i) }
    r.record("sum", x.description)
}
