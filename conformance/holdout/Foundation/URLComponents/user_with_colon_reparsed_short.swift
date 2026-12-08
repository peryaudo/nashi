// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_user_with_colon_reparsed_short(_ r: Recorder) {
    var c = URLComponents()
    c.scheme = "ftp"
    c.host = "h"
    c.user = "u:v"
    guard let text = c.string, let again = URLComponents(string: text) else {
        r.record("reparsed", false)
        return
    }
    r.record("reparsed", true)
    r.record("user", again.user)
    r.record("password", again.password)
}
