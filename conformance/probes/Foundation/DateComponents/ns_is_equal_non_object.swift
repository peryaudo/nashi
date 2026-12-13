// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_ns_is_equal_non_object(_ r: Recorder) {
    let a = NSDateComponents()
    r.record("nil", a.isEqual(nil))
    r.record("string", a.isEqual("x"))
    r.record("self", a.isEqual(a))
    r.record("dateComponentsValue", a.isEqual(DateComponents()))
}
