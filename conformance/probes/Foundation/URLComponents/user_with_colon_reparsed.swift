// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_user_with_colon_reparsed(_ r: Recorder) {
    var c = URLComponents()
    c.scheme = "http"
    c.host = "example.com"
    c.path = "/"
    c.user = "a b:c@d/\u{E9}?#[]"
    guard let text = c.string, let again = URLComponents(string: text) else {
        r.record("reparsed", false)
        return
    }
    r.record("reparsed", true)
    r.record("user", again.user)
    r.record("password", again.password)
}
