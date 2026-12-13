// SPDX-License-Identifier: Apache-2.0
// E7: how a fractional Float renders under NSInvalidValue at Cocoa code 2049.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_e7_other_code_float(_ r: Recorder) {
    let native = NSError(
        domain: NSCocoaErrorDomain, code: 2049,
        userInfo: ["NSInvalidValue": Float(0.1)])
    let boxed = NSError(
        domain: NSCocoaErrorDomain, code: 2049,
        userInfo: ["NSInvalidValue": NSNumber(value: Float(0.1))])
    r.record("description", native.description)
    r.record("boxed_description", boxed.description)
    r.record("localized", native.localizedDescription)
    r.record("failureReason_is_nil", native.localizedFailureReason == nil)
    r.record("failureReason", native.localizedFailureReason ?? "")
}
