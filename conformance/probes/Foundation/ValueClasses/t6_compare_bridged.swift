// SPDX-License-Identifier: Apache-2.0
// T6: compare(_:) of a date with the Date bridged from it: the raw value.
import Foundation
import ProbeKit

/// An NSDate of an interval since the reference date.
private func nd(_ t: Double) -> NSDate { NSDate(timeIntervalSinceReferenceDate: t) }

func probe_Foundation_ValueClasses_t6_compare_bridged(_ r: Recorder) {
    let d = nd(123.456)
    r.record("result", d.compare(d as Date).rawValue)
}
