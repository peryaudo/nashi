// SPDX-License-Identifier: Apache-2.0
// T8: == between an NSDate and the NSDate of init(timeIntervalSince1970:) of the same moment.
import Foundation
import ProbeKit

/// An NSDate of an interval since the reference date.
private func nd(_ t: Double) -> NSDate { NSDate(timeIntervalSinceReferenceDate: t) }

func probe_Foundation_ValueClasses_t8_eq_same_interval_other(_ r: Recorder) {
    r.record("eq", nd(-7) == NSDate(timeIntervalSince1970: NSTimeIntervalSince1970 - 7))
}
