// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_password_set_encodes(_ r: Recorder) {
    guard var c = URLComponents(string: "http://u@example.com/") else {
        r.record("parsed", false)
        return
    }
    c.password = "p@ss:w/rd #?\u{E9}"
    r.record("password", c.password)
    r.record("percentEncodedPassword", c.percentEncodedPassword)
    r.record("string", c.string)
}
