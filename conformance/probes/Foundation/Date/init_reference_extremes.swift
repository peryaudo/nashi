// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_init_reference_extremes(_ r: Recorder) {
    let largest = Double.greatestFiniteMagnitude
    let smallest = Double.leastNonzeroMagnitude
    r.record("largestKept", Date(timeIntervalSinceReferenceDate: largest).timeIntervalSinceReferenceDate == largest)
    r.record("negativeLargestKept", Date(timeIntervalSinceReferenceDate: -largest).timeIntervalSinceReferenceDate == -largest)
    r.record("smallestKept", Date(timeIntervalSinceReferenceDate: smallest).timeIntervalSinceReferenceDate == smallest)
}
