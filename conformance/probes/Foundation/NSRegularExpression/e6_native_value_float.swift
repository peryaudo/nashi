// SPDX-License-Identifier: Apache-2.0
// E6: the same for an unboxed Float, whose digits tell the two widths apart.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_e6_native_value_float(_ r: Recorder) {
    let e = NSError(
        domain: NSCocoaErrorDomain, code: 2048,
        userInfo: ["NSInvalidValue": Float(0.1)])
    r.record("localized", e.localizedDescription)
    r.record("description", e.description)
    r.record("failureReason_is_nil", e.localizedFailureReason == nil)
    r.record("failureReason", e.localizedFailureReason ?? "")
}
