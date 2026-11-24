// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_password_set_nil(_ r: Recorder) {
    guard var c = URLComponents(string: "http://user:pw@example.com/") else {
        r.record("parsed", false)
        return
    }
    c.password = nil
    r.record("user", c.user)
    r.record("password", c.password)
    r.record("string", c.string)
}
