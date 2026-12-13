// SPDX-License-Identifier: Apache-2.0
// A quotient rounded at NSDecimalNoScale and at scale 2.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_nsdecimalnoscale_divide_round(_ r: Recorder) {
    let q = Decimal(1) / Decimal(3)
    var number = q
    var full = Decimal()
    NSDecimalRound(&full, &number, Int(NSDecimalNoScale), .plain)
    var two = Decimal()
    NSDecimalRound(&two, &number, 2, .plain)
    r.record("unchanged", full == q)
    r.record("two", two.description)
}
