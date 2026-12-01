// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_b2_throw_catch_enum_E: Error {
    case a, b
}

func probe_Foundation_NSError_b2_throw_catch_enum(_ r: Recorder) {
    func suffix(_ s: String) -> String { String(s.split(separator: ".").last ?? "") }
    func fail() throws { throw PE_b2_throw_catch_enum_E.b }
    do {
        try fail()
        r.record("caught", false)
    } catch let x as NSError {
        r.record("domain_is_reflecting", x.domain == String(reflecting: PE_b2_throw_catch_enum_E.self))
        r.record("domain_suffix", suffix(x.domain))
        r.record("code", x.code)
    } catch {
        r.record("caught_other", true)
    }
}
