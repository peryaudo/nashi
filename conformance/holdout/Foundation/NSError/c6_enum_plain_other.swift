// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_c6_enum_plain_other_E: Error {
    case a, b, c, d
}

func probe_Foundation_NSError_c6_enum_plain_other(_ r: Recorder) {
    func suffix(_ s: String) -> String { String(s.split(separator: ".").last ?? "") }
    let n = PE_c6_enum_plain_other_E.a as NSError
    r.record("domain_is_reflecting", n.domain == String(reflecting: PE_c6_enum_plain_other_E.self))
    r.record("domain_suffix", suffix(n.domain))
    r.record("codes", [PE_c6_enum_plain_other_E.d, .c, .a].map { ($0 as NSError).code })
}
