// SPDX-License-Identifier: Apache-2.0
// E6: the texts of Cocoa error 2048 whose NSInvalidValue is an unboxed infinity.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_e6_native_value_infinity(_ r: Recorder) {
    let e = NSError(
        domain: NSCocoaErrorDomain, code: 2048,
        userInfo: ["NSInvalidValue": Double.infinity])
    r.record("localized", e.localizedDescription)
    r.record("description", e.description)
    r.record("failureReason_is_nil", e.localizedFailureReason == nil)
    r.record("failureReason", e.localizedFailureReason ?? "")
}
