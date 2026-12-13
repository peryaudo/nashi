// SPDX-License-Identifier: Apache-2.0
// E6: the texts of Cocoa error 2048 whose NSInvalidValue is another large unsigned integer.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_error_unsigned_value(_ r: Recorder) {
    let e = NSError(
        domain: NSCocoaErrorDomain, code: 2048,
        userInfo: ["NSInvalidValue": NSNumber(value: UInt64(9_223_372_036_854_775_809))])
    r.record("localized", e.localizedDescription)
    r.record("description", e.description)
    r.record("failureReason_is_nil", e.localizedFailureReason == nil)
    r.record("failureReason", e.localizedFailureReason ?? "")
}
