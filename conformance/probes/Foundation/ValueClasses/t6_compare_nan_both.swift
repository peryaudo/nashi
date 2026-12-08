// SPDX-License-Identifier: Apache-2.0
// T6: compare(_:) of the date .nan with the date .nan: the raw value. May end the process; alone.
import Foundation
import ProbeKit

/// An NSDate of an interval since the reference date.
private func nd(_ t: Double) -> NSDate { NSDate(timeIntervalSinceReferenceDate: t) }

func probe_Foundation_ValueClasses_t6_compare_nan_both(_ r: Recorder) {
    r.record("result", nd(.nan).compare(Date(timeIntervalSinceReferenceDate: .nan)).rawValue)
}
