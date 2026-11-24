// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_password_set_allowed_punctuation(_ r: Recorder) {
    guard var c = URLComponents(string: "http://u@example.com/") else {
        r.record("parsed", false)
        return
    }
    c.password = "-._~!$&'()*+,;="
    r.record("percentEncodedPassword", c.percentEncodedPassword)
}
