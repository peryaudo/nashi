// SPDX-License-Identifier: Apache-2.0
// B7: AnyHashable of an NSDate against AnyHashable of a Date of the same interval; the base of the first.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_b7_anyhashable_date(_ r: Recorder) {
    let a = AnyHashable(NSDate(timeIntervalSinceReferenceDate: 8))
    let b = AnyHashable(Date(timeIntervalSinceReferenceDate: 8))
    r.record("equal", a == b)
    r.record("base_is_date", a.base is Date)
    r.record("set_count", Set([a, b]).count)
}
