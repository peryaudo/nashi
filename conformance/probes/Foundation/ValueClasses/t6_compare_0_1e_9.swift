// SPDX-License-Identifier: Apache-2.0
// T6: compare(_:) of the date 0 with the date 1e-9: the raw value.
import Foundation
import ProbeKit

/// An NSDate of an interval since the reference date.
private func nd(_ t: Double) -> NSDate { NSDate(timeIntervalSinceReferenceDate: t) }

func probe_Foundation_ValueClasses_t6_compare_0_1e_9(_ r: Recorder) {
    r.record("result", nd(0).compare(Date(timeIntervalSinceReferenceDate: 1e-9)).rawValue)
}
