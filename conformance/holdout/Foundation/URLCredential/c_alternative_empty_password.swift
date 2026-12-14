// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_c_alternative_empty_password(_ r: Recorder) {
    let value = URLCredential(user: "guest", password: "", persistence: .forSession)
    r.record("user", value.user)
    r.record("password", value.password)
    r.record("hasPassword", value.hasPassword)
    r.record("persistence", value.persistence.rawValue)
}
