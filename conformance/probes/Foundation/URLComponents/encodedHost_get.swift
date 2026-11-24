// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_encodedHost_get(_ r: Recorder) {
    guard let c = URLComponents(string: "http://example.com/") else {
        r.record("parsed", false)
        return
    }
    r.record("encodedHost", c.encodedHost)
}
