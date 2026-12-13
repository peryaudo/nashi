// SPDX-License-Identifier: Apache-2.0
// nextUp of the greatest and nextDown of the least finite magnitude, and of NaN.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_next_up_down_extremes(_ r: Recorder) {
    r.record("greatest_up", Decimal.greatestFiniteMagnitude.nextUp.description)
    r.record("least_down", Decimal.leastFiniteMagnitude.nextDown.description)
    r.record("nan_up", Decimal.nan.nextUp.isNaN)
    r.record("nan_down", Decimal.nan.nextDown.isNaN)
}
