// SPDX-License-Identifier: Apache-2.0
// ulp of zero, NaN and the greatest magnitude.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_ulp_extremes(_ r: Recorder) {
    r.record("zero", Decimal(0).ulp.description)
    r.record("nan", Decimal.nan.ulp.isNaN)
    r.record("greatest", Decimal.greatestFiniteMagnitude.ulp.description)
}
