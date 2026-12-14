// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_k_accept_policy(_ r: Recorder) {
    let cases: [(String, HTTPCookie.AcceptPolicy)] = [
        ("always", .always), ("never", .never), ("main_document", .onlyFromMainDocumentDomain)
    ]
    for (label, policy) in cases { r.record(label, policy.rawValue) }
    for raw in [0, 1, 2, 3, UInt.max] {
        let policy = HTTPCookie.AcceptPolicy(rawValue: raw)
        r.record("input_" + String(raw), cases.first { $0.1 == policy }?.0)
    }
}
