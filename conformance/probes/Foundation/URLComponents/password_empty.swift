// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_password_empty(_ r: Recorder) {
    guard let c = URLComponents(string: "http://u:@example.com/") else {
        r.record("parsed", false)
        return
    }
    r.record("user", c.user)
    r.record("password", c.password)
    r.record("string", c.string)
}
