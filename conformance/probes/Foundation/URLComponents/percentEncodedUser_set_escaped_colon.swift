// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_percentEncodedUser_set_escaped_colon(_ r: Recorder) {
    var c = URLComponents()
    c.host = "h"
    c.percentEncodedUser = "a%3Ab"
    r.record("percentEncodedUser", c.percentEncodedUser)
    r.record("string", c.string)
}
