// SPDX-License-Identifier: Apache-2.0
// distance(to:) with NaN and past the range.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_distance_to_extremes(_ r: Recorder) {
    r.record("nan", Decimal(1).distance(to: Decimal.nan).isNaN)
    r.record("overflow", Decimal.leastFiniteMagnitude.distance(to: Decimal.greatestFiniteMagnitude).description)
}
