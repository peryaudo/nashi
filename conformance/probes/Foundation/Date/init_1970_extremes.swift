// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_init_1970_extremes(_ r: Recorder) {
    let largest = Double.greatestFiniteMagnitude
    r.record("largest", Date(timeIntervalSince1970: largest).timeIntervalSinceReferenceDate == largest)
    r.record("smallestIsOffset", Date(timeIntervalSince1970: Double.leastNonzeroMagnitude).timeIntervalSinceReferenceDate == -978307200.0)
}
