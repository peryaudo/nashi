// SPDX-License-Identifier: Apache-2.0
// T6: compare(_:) of the date 7e8 with the date 7e8 + 1e-6: the raw value.
import Foundation
import ProbeKit

/// An NSDate of an interval since the reference date.
private func nd(_ t: Double) -> NSDate { NSDate(timeIntervalSinceReferenceDate: t) }

func probe_Foundation_ValueClasses_t6_compare_7e8_micro(_ r: Recorder) {
    r.record("result", nd(7e8).compare(Date(timeIntervalSinceReferenceDate: 7e8 + 1e-6)).rawValue)
}
