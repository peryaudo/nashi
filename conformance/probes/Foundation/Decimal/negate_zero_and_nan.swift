// SPDX-License-Identifier: Apache-2.0
// negate() of zero and NaN (U18).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_negate_zero_and_nan(_ r: Recorder) {
    var zero = Decimal(0)
    zero.negate()
    r.record("zero", zero.description)
    r.record("zero_sign", String(describing: zero.sign))
    var nan = Decimal.nan
    nan.negate()
    r.record("nan", nan.isNaN)
    r.record("nan_description", nan.description)
}
