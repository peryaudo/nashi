// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_percentEncodedPassword_set_two_escaped_colons(_ r: Recorder) {
    var c = URLComponents()
    c.host = "h"
    c.percentEncodedUser = "u"
    c.percentEncodedPassword = "%3A%3A"
    r.record("percentEncodedPassword", c.percentEncodedPassword)
    r.record("password", c.password)
}
