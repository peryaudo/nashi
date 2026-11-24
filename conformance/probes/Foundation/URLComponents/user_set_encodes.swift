// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_user_set_encodes(_ r: Recorder) {
    guard var c = URLComponents(string: "http://example.com/") else {
        r.record("parsed", false)
        return
    }
    c.user = "a b:c@d/\u{E9}?#[]"
    r.record("user", c.user)
    r.record("percentEncodedUser", c.percentEncodedUser)
    r.record("string", c.string)
}
