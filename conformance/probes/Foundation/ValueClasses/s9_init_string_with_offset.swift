// SPDX-License-Identifier: Apache-2.0
// S9: the deprecated NSDate(string: "2001-03-24 10:45:32 +0600"): nil, or the interval.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_s9_init_string_with_offset(_ r: Recorder) {
    let d = NSDate(string: "2001-03-24 10:45:32 +0600")
    r.record("non_nil", d != nil)
    r.record("value", d?.timeIntervalSinceReferenceDate)
}
