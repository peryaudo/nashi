// SPDX-License-Identifier: Apache-2.0
// T6: compare(_:) of the date 1 with the date 1: the raw value.
import Foundation
import ProbeKit

/// An NSDate of an interval since the reference date.
private func nd(_ t: Double) -> NSDate { NSDate(timeIntervalSinceReferenceDate: t) }

func probe_Foundation_ValueClasses_t6_compare_1_1(_ r: Recorder) {
    r.record("result", nd(1).compare(Date(timeIntervalSinceReferenceDate: 1)).rawValue)
}
