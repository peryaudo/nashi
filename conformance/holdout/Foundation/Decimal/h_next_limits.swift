// SPDX-License-Identifier: Apache-2.0
// nextUp and nextDown at the ends of the range.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_h_next_limits(_ r: Recorder) {
    r.record("greatest_down", Decimal.greatestFiniteMagnitude.nextDown.description)
    r.record("least_up", Decimal.leastFiniteMagnitude.nextUp.description)
    r.record("tiny_down", Decimal.leastNonzeroMagnitude.nextDown.description)
}
