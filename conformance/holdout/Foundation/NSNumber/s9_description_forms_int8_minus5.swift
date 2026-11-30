// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_s9_description_forms_int8_minus5(_ r: Recorder) {
    let n = NSNumber(value: Int8(-5))
    r.record("description", n.description)
    r.record("debugDescription", n.debugDescription)
    r.record("describing", String(describing: n))
    r.record("interpolation", "\(n)")
    r.record("stringValue", n.stringValue)
}
