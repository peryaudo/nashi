// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_c_alternative_unicode_long(_ r: Recorder) {
    let value = URLCredential(user: "雨", password: String(repeating: "ä", count: 1024), persistence: .forSession)
    r.record("user", value.user)
    r.record("password", value.password)
    r.record("hasPassword", value.hasPassword)
    r.record("persistence", value.persistence.rawValue)
}
