// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_password_with_colons(_ r: Recorder) {
    guard let c = URLComponents(string: "http://u:a:b:c@example.com/") else {
        r.record("parsed", false)
        return
    }
    r.record("user", c.user)
    r.record("password", c.password)
}
