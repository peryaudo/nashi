// SPDX-License-Identifier: Apache-2.0
// E7: how another fractional Float renders under NSInvalidValue in a custom domain.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_error_custom_domain_float(_ r: Recorder) {
    let native = NSError(
        domain: "probe.domain", code: 2048,
        userInfo: ["NSInvalidValue": Float(0.3)])
    let boxed = NSError(
        domain: "probe.domain", code: 2048,
        userInfo: ["NSInvalidValue": NSNumber(value: Float(0.3))])
    r.record("description", native.description)
    r.record("boxed_description", boxed.description)
    r.record("localized", native.localizedDescription)
    r.record("failureReason_is_nil", native.localizedFailureReason == nil)
    r.record("failureReason", native.localizedFailureReason ?? "")
}
