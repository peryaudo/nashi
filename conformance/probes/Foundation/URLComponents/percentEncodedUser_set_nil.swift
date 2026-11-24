// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_percentEncodedUser_set_nil(_ r: Recorder) {
    guard var c = URLComponents(string: "http://u:p@example.com/") else {
        r.record("parsed", false)
        return
    }
    c.percentEncodedUser = nil
    r.record("user", c.user)
    r.record("string", c.string)
}
