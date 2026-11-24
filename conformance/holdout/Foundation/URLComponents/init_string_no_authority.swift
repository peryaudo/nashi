// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_init_string_no_authority(_ r: Recorder) {
    guard let c = URLComponents(string: "mailto:user@example.com") else {
        r.record("parsed", false)
        return
    }
    r.record("scheme", c.scheme)
    r.record("user", c.user)
    r.record("host", c.host)
    r.record("path", c.path)
}
