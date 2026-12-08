// SPDX-License-Identifier: Apache-2.0
// T8: != between two NSDate of different intervals.
import Foundation
import ProbeKit

/// An NSDate of an interval since the reference date.
private func nd(_ t: Double) -> NSDate { NSDate(timeIntervalSinceReferenceDate: t) }

func probe_Foundation_ValueClasses_t8_ne_different(_ r: Recorder) {
    r.record("ne", nd(1) != nd(2))
}
