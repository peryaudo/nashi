// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_minus_distant(_ r: Recorder) {
    r.record("beforeFuture", (Date.distantFuture - 1).timeIntervalSinceReferenceDate)
    r.record("beforePast", (Date.distantPast - 86400).timeIntervalSinceReferenceDate)
    r.record("sameAsPlusNegated", Date.distantPast - 0.5 == Date.distantPast + -0.5)
    r.record("negativeInfinity", (Date.distantPast - Double.infinity).timeIntervalSinceReferenceDate)
}
