// SPDX-License-Identifier: Apache-2.0
// The descriptions of the four magnitude constants (U20).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_constants_magnitudes(_ r: Recorder) {
    r.record("greatestFiniteMagnitude", Decimal.greatestFiniteMagnitude.description)
    r.record("leastFiniteMagnitude", Decimal.leastFiniteMagnitude.description)
    r.record("leastNormalMagnitude", Decimal.leastNormalMagnitude.description)
    r.record("leastNonzeroMagnitude", Decimal.leastNonzeroMagnitude.description)
}
