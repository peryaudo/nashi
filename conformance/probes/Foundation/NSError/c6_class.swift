// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class PE_c6_class_E: Error {
    let x = 1
}

func probe_Foundation_NSError_c6_class(_ r: Recorder) {
    func suffix(_ s: String) -> String { String(s.split(separator: ".").last ?? "") }
    let n = (PE_c6_class_E() as any Error) as NSError
    r.record("domain_is_reflecting", n.domain == String(reflecting: PE_c6_class_E.self))
    r.record("domain_suffix", suffix(n.domain))
    r.record("code", n.code)
}
