// SPDX-License-Identifier: Apache-2.0
// E6: the texts of Cocoa error 2048 whose NSInvalidValue is a boxed Boolean.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_e6_invalid_value_boolean(_ r: Recorder) {
    let e = NSError(
        domain: NSCocoaErrorDomain, code: 2048,
        userInfo: ["NSInvalidValue": NSNumber(value: true)])
    r.record("localized", e.localizedDescription)
    r.record("description", e.description)
    r.record("failureReason_is_nil", e.localizedFailureReason == nil)
    r.record("failureReason", e.localizedFailureReason ?? "")
}
