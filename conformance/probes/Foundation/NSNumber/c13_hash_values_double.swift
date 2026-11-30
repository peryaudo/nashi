// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c13_hash_values_double(_ r: Recorder) {
    r.record("half", String(NSNumber(value: Double(0.5)).hash))
    r.record("oneAndHalf", String(NSNumber(value: Double(1.5)).hash))
    r.record("negativeZero", String(NSNumber(value: Double(-0.0)).hash))
    r.record("nan", String(NSNumber(value: Double.nan).hash))
}
