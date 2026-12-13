// SPDX-License-Identifier: Apache-2.0
// init(signOf:magnitudeOf:) with zero and NaN on either side.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_init_signof_zero_and_nan(_ r: Recorder) {
    r.record("sign_of_zero", Decimal(signOf: 0, magnitudeOf: -3).description)
    r.record("magnitude_zero", Decimal(signOf: -1, magnitudeOf: 0).description)
    r.record("sign_of_nan", Decimal(signOf: Decimal.nan, magnitudeOf: 3).description)
    r.record("magnitude_nan", Decimal(signOf: -1, magnitudeOf: Decimal.nan).description)
}
