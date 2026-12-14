// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_e_credential_user_case(_ r: Recorder) {
    let lhs = URLCredential(user: "u", password: "p", persistence: .forSession)
    let rhs = URLCredential(user: "U", password: "p", persistence: .forSession)
    r.record("equal", lhs == rhs)
    r.record("isEqual", lhs.isEqual(rhs))
    r.record("sameHashWhenEqual", lhs == rhs ? lhs.hash == rhs.hash : nil)
}
