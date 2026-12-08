// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_percentEncodedPassword_set_unescaped_colon(_ r: Recorder) {
    var c = URLComponents()
    c.host = "h"
    c.percentEncodedUser = "u"
    c.percentEncodedPassword = "a:b"
    r.record("percentEncodedPassword", c.percentEncodedPassword)
    r.record("string", c.string)
}
