// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_percentEncodedUser_set(_ r: Recorder) {
    guard var c = URLComponents(string: "http://example.com/") else {
        r.record("parsed", false)
        return
    }
    c.percentEncodedUser = "a%40b"
    r.record("percentEncodedUser", c.percentEncodedUser)
    r.record("user", c.user)
    r.record("string", c.string)
}
