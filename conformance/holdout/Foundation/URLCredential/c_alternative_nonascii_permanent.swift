// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_c_alternative_nonascii_permanent(_ r: Recorder) {
    let value = URLCredential(user: "élise", password: "p", persistence: .permanent)
    r.record("user", value.user)
    r.record("password", value.password)
    r.record("hasPassword", value.hasPassword)
    r.record("persistence", value.persistence.rawValue)
}
