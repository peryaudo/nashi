// SPDX-License-Identifier: Apache-2.0
// nan and quietNaN (U20).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_constants_nan(_ r: Recorder) {
    r.record("quiet_is_nan", Decimal.quietNaN.isNaN)
    r.record("nan_is_nan", Decimal.nan.isNaN)
    r.record("equal", Decimal.nan == Decimal.quietNaN)
    r.record("description", Decimal.quietNaN.description)
}
