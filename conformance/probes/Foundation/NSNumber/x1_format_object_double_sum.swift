// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_x1_format_object_double_sum(_ r: Recorder) {
    let n = NSNumber(value: Double(0.1) + 0.2)
    r.record("formatted", String(format: "%@", n))
    r.record("stringValue", n.stringValue)
}
