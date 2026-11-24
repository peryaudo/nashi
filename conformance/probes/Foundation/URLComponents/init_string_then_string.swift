// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_init_string_then_string(_ r: Recorder) {
    guard let c = URLComponents(string: "https://user:pass@example.com:8443/a/b%20c?q=1&r=two%20words#frag%2Fx") else {
        r.record("parsed", false)
        return
    }
    r.record("string", c.string)
    r.record("same", c.string == "https://user:pass@example.com:8443/a/b%20c?q=1&r=two%20words#frag%2Fx")
}
