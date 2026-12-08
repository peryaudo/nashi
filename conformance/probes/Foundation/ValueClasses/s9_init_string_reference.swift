// SPDX-License-Identifier: Apache-2.0
// S9: the deprecated NSDate(string: "2001-01-01 00:00:00 +0000"): nil, or the interval.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_s9_init_string_reference(_ r: Recorder) {
    let d = NSDate(string: "2001-01-01 00:00:00 +0000")
    r.record("non_nil", d != nil)
    r.record("value", d?.timeIntervalSinceReferenceDate)
}
