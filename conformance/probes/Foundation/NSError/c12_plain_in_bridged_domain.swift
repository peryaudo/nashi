// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_c12_plain_in_bridged_domain_E: CustomNSError, LocalizedError {
    case a
    static var errorDomain: String { "probe.NSError.c12_plain_in_bridged_domain" }
    var errorCode: Int { 12 }
    var errorDescription: String? { "FROM-PROTOCOL" }
}

func probe_Foundation_NSError_c12_plain_in_bridged_domain(_ r: Recorder) {
    let bridged = PE_c12_plain_in_bridged_domain_E.a as NSError
    _ = bridged.localizedDescription
    let other = "probe.NSError.c12_plain_in_bridged_domain" + ".without_provider"
    let expected = NSError(domain: other, code: 12).localizedDescription.replacingOccurrences(of: other, with: "probe.NSError.c12_plain_in_bridged_domain")
    let plain = NSError(domain: bridged.domain, code: bridged.code)
    let text = plain.localizedDescription
    r.record("localizedDescription", text)
    r.record("is_protocol", text == "FROM-PROTOCOL")
    r.record("is_default", text == expected)
    NSError.setUserInfoValueProvider(forDomain: "probe.NSError.c12_plain_in_bridged_domain", provider: nil)
}
