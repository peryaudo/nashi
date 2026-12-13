// SPDX-License-Identifier: Apache-2.0
// E7: how an infinite Double renders under NSInvalidValue at Cocoa code 2049.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_e7_other_code_infinity(_ r: Recorder) {
    let native = NSError(
        domain: NSCocoaErrorDomain, code: 2049,
        userInfo: ["NSInvalidValue": Double.infinity])
    let boxed = NSError(
        domain: NSCocoaErrorDomain, code: 2049,
        userInfo: ["NSInvalidValue": NSNumber(value: Double.infinity)])
    r.record("description", native.description)
    r.record("boxed_description", boxed.description)
    r.record("localized", native.localizedDescription)
    r.record("failureReason_is_nil", native.localizedFailureReason == nil)
    r.record("failureReason", native.localizedFailureReason ?? "")
}
