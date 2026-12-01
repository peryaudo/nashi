// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

struct PE_c1_defaults_struct_E: CustomNSError {
    let x = 1
}

func probe_Foundation_NSError_c1_defaults_struct(_ r: Recorder) {
    func suffix(_ s: String) -> String { String(s.split(separator: ".").last ?? "") }
    let domain = PE_c1_defaults_struct_E.errorDomain
    r.record("domain_is_reflecting", domain == String(reflecting: PE_c1_defaults_struct_E.self))
    r.record("domain_suffix", suffix(domain))
    r.record("codes", [PE_c1_defaults_struct_E()].map { $0.errorCode })
    r.record("userInfo_counts", [PE_c1_defaults_struct_E()].map { $0.errorUserInfo.count })
}
