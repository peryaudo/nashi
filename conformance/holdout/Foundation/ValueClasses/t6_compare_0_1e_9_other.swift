// SPDX-License-Identifier: Apache-2.0
// T6: compare(_:) of the date 1e-12 with the date 0: the raw value.
import Foundation
import ProbeKit

/// An NSDate of an interval since the reference date.
private func nd(_ t: Double) -> NSDate { NSDate(timeIntervalSinceReferenceDate: t) }

func probe_Foundation_ValueClasses_t6_compare_0_1e_9_other(_ r: Recorder) {
    r.record("result", nd(1e-12).compare(Date(timeIntervalSinceReferenceDate: 0)).rawValue)
}
