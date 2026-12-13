// SPDX-License-Identifier: Apache-2.0
// E7: how a Boolean renders under NSInvalidValue in a custom domain.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_e7_custom_domain_boolean(_ r: Recorder) {
    let native = NSError(
        domain: "probe.domain", code: 2048,
        userInfo: ["NSInvalidValue": true])
    let boxed = NSError(
        domain: "probe.domain", code: 2048,
        userInfo: ["NSInvalidValue": NSNumber(value: true)])
    r.record("description", native.description)
    r.record("boxed_description", boxed.description)
    r.record("localized", native.localizedDescription)
    r.record("failureReason_is_nil", native.localizedFailureReason == nil)
    r.record("failureReason", native.localizedFailureReason ?? "")
}
