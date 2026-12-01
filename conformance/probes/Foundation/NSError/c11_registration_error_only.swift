// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_c11_registration_error_only_E: Error {
    case a
}

func probe_Foundation_NSError_c11_registration_error_only(_ r: Recorder) {
    let d = String(reflecting: PE_c11_registration_error_only_E.self)
    func state() -> Bool { NSError.userInfoValueProvider(forDomain: d) == nil }
    r.record("before_cast_is_nil", state())
    let n = PE_c11_registration_error_only_E.a as NSError
    r.record("domain_is_expected", n.domain == d)
    r.record("after_cast_is_nil", state())
    _ = n.userInfo
    r.record("after_userInfo_is_nil", state())
    _ = n.localizedDescription
    r.record("after_description_is_nil", state())
    NSError.setUserInfoValueProvider(forDomain: d, provider: nil)
}
