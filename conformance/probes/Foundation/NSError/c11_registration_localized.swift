// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_c11_registration_localized_E: CustomNSError, LocalizedError {
    case a
    static var errorDomain: String { "probe.NSError.c11_registration_localized" }
    var errorDescription: String? { "C11-DESC" }
}

func probe_Foundation_NSError_c11_registration_localized(_ r: Recorder) {
    let d = "probe.NSError.c11_registration_localized"
    func state() -> Bool { NSError.userInfoValueProvider(forDomain: d) == nil }
    r.record("before_cast_is_nil", state())
    let n = PE_c11_registration_localized_E.a as NSError
    r.record("domain_is_expected", n.domain == d)
    r.record("after_cast_is_nil", state())
    _ = n.userInfo
    r.record("after_userInfo_is_nil", state())
    _ = n.localizedDescription
    r.record("after_description_is_nil", state())
    NSError.setUserInfoValueProvider(forDomain: d, provider: nil)
}
