// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b11_optional_int_coerced_to_nsnumber_optional(_ r: Recorder) {
    let oi: Int? = 3
    let o = oi as NSNumber?
    r.record("nonNil", o != nil)
    r.record("stringValue", o.map { $0.stringValue })
}
