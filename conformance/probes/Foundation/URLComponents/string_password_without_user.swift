// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_string_password_without_user(_ r: Recorder) {
    var c = URLComponents()
    c.host = "example.com"
    c.password = "secret"
    r.record("string", c.string)
    r.record("user", c.user)
}
