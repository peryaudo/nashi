// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_c1_defaults_enum_other_E: CustomNSError {
    case p, q, r, s, t
}

func probe_Foundation_NSError_c1_defaults_enum_other(_ r: Recorder) {
    func suffix(_ s: String) -> String { String(s.split(separator: ".").last ?? "") }
    let domain = PE_c1_defaults_enum_other_E.errorDomain
    r.record("domain_is_reflecting", domain == String(reflecting: PE_c1_defaults_enum_other_E.self))
    r.record("domain_suffix", suffix(domain))
    r.record("codes", [PE_c1_defaults_enum_other_E.t, .p, .s].map { $0.errorCode })
    r.record("userInfo_counts", [PE_c1_defaults_enum_other_E.t, .p, .s].map { $0.errorUserInfo.count })
}
