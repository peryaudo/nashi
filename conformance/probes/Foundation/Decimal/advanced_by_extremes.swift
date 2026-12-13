// SPDX-License-Identifier: Apache-2.0
// advanced(by:) with NaN and past the range.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_advanced_by_extremes(_ r: Recorder) {
    r.record("nan", Decimal(1).advanced(by: Decimal.nan).isNaN)
    r.record("overflow", Decimal.greatestFiniteMagnitude.advanced(by: Decimal.greatestFiniteMagnitude).description)
}
