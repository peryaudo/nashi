// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_d_alternative_credential(_ r: Recorder) {
    let value = URLCredential(user: "login-unicode-ü", password: "pass-unicode-雨", persistence: .forSession)
    r.record("containsUser", value.description.contains("login-unicode-ü"))
    r.record("containsPassword", value.description.contains("pass-unicode-雨"))
}
