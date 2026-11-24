// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_percentEncodedPassword_absent(_ r: Recorder) {
    guard let c = URLComponents(string: "http://u@example.com/") else {
        r.record("parsed", false)
        return
    }
    r.record("isNil", c.percentEncodedPassword == nil)
}
