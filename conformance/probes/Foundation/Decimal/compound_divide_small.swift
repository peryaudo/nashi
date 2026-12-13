// SPDX-License-Identifier: Apache-2.0
// /= of the least magnitude by ten.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compound_divide_small(_ r: Recorder) {
    var x = Decimal.leastNonzeroMagnitude
    x /= 10
    r.record("description", x.description)
    r.record("isZero", x.isZero)
    r.record("isNaN", x.isNaN)
}
