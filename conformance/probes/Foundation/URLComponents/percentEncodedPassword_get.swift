// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_percentEncodedPassword_get(_ r: Recorder) {
    guard let c = URLComponents(string: "http://u:p%3Aw@example.com/") else {
        r.record("parsed", false)
        return
    }
    r.record("percentEncodedPassword", c.percentEncodedPassword)
}
