// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_password_get_decodes(_ r: Recorder) {
    guard let c = URLComponents(string: "http://u:p%3Aw%20d@example.com/") else {
        r.record("parsed", false)
        return
    }
    r.record("password", c.password)
    r.record("percentEncodedPassword", c.percentEncodedPassword)
}
