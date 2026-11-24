// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_user_get_decodes(_ r: Recorder) {
    guard let c = URLComponents(string: "http://us%40er@example.com/") else {
        r.record("parsed", false)
        return
    }
    r.record("user", c.user)
    r.record("percentEncodedUser", c.percentEncodedUser)
}
