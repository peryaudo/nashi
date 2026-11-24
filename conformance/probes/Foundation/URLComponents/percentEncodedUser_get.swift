// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_percentEncodedUser_get(_ r: Recorder) {
    guard let c = URLComponents(string: "http://a%40b@example.com/") else {
        r.record("parsed", false)
        return
    }
    r.record("percentEncodedUser", c.percentEncodedUser)
}
