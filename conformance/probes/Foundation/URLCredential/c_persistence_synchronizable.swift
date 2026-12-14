// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_c_persistence_synchronizable(_ r: Recorder) {
    let value = URLCredential(user: "u", password: "p", persistence: .synchronizable)
    r.record("user", value.user)
    r.record("password", value.password)
    r.record("hasPassword", value.hasPassword)
    r.record("persistence", value.persistence.rawValue)
}
