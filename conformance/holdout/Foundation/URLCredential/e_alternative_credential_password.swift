// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_e_alternative_credential_password(_ r: Recorder) {
    let lhs = URLCredential(user: "alex", password: "first", persistence: .forSession)
    let rhs = URLCredential(user: "alex", password: "second", persistence: .forSession)
    r.record("equal", lhs == rhs)
    r.record("isEqual", lhs.isEqual(rhs))
    r.record("sameHashWhenEqual", lhs == rhs ? lhs.hash == rhs.hash : nil)
}
