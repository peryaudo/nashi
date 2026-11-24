// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_percentEncodedPassword_set(_ r: Recorder) {
    guard var c = URLComponents(string: "http://u@example.com/") else {
        r.record("parsed", false)
        return
    }
    c.percentEncodedPassword = "p%3Aw"
    r.record("percentEncodedPassword", c.percentEncodedPassword)
    r.record("password", c.password)
    r.record("string", c.string)
}
