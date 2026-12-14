// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_e_alternative_credential_copy(_ r: Recorder) {
    let value = URLCredential(user: "alice", password: "p", persistence: .forSession)
    let copy = value.copy() as? URLCredential
    r.record("sameObject", copy === value)
    r.record("equal", copy == value)
    r.record("class", copy.map { String(describing: type(of: $0)) })
}
