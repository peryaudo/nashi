// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_s9_description_forms_double_sum(_ r: Recorder) {
    let n = NSNumber(value: Double(0.1) + 0.2)
    r.record("description", n.description)
    r.record("debugDescription", n.debugDescription)
    r.record("describing", String(describing: n))
    r.record("interpolation", "\(n)")
    r.record("stringValue", n.stringValue)
}
