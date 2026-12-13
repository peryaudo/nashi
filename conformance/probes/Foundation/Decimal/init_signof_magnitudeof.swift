// SPDX-License-Identifier: Apache-2.0
// init(signOf:magnitudeOf:) with mixed signs (U7).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_init_signof_magnitudeof(_ r: Recorder) {
    r.record("minus_from_first", Decimal(signOf: -1, magnitudeOf: 2).description)
    r.record("plus_from_first", Decimal(signOf: 1, magnitudeOf: -2).description)
    r.record("both_minus", Decimal(signOf: -1, magnitudeOf: -2).description)
}
