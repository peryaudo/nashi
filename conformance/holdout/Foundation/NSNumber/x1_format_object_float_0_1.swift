// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_x1_format_object_float_0_1(_ r: Recorder) {
    let n = NSNumber(value: Float(0.1))
    r.record("formatted", String(format: "%@", n))
    r.record("stringValue", n.stringValue)
}
