// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_ns_is_equal_other_fields(_ r: Recorder) {
    let a = NSDateComponents(); a.hour = 3
    let b = NSDateComponents(); b.hour = 3
    r.record("same", a.isEqual(b))
    b.minute = 0
    r.record("minuteZero", a.isEqual(b))
    r.record("hashEqualAfterDiff", a.hash == b.hash)
}
