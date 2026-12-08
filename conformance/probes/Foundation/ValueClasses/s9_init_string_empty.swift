// SPDX-License-Identifier: Apache-2.0
// S9: the deprecated NSDate(string: ""): nil, or the interval.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_s9_init_string_empty(_ r: Recorder) {
    let d = NSDate(string: "")
    r.record("non_nil", d != nil)
    r.record("value", d?.timeIntervalSinceReferenceDate)
}
