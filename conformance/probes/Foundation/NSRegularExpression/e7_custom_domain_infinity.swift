// SPDX-License-Identifier: Apache-2.0
// E7: how an infinite Double renders under NSInvalidValue in a custom domain.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_e7_custom_domain_infinity(_ r: Recorder) {
    let native = NSError(
        domain: "probe.domain", code: 2048,
        userInfo: ["NSInvalidValue": Double.infinity])
    let boxed = NSError(
        domain: "probe.domain", code: 2048,
        userInfo: ["NSInvalidValue": NSNumber(value: Double.infinity)])
    r.record("description", native.description)
    r.record("boxed_description", boxed.description)
    r.record("localized", native.localizedDescription)
    r.record("failureReason_is_nil", native.localizedFailureReason == nil)
    r.record("failureReason", native.localizedFailureReason ?? "")
}
