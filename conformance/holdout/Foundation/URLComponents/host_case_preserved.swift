// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_host_case_preserved(_ r: Recorder) {
    guard let c = URLComponents(string: "http://EXAMPLE.Com/") else {
        r.record("parsed", false)
        return
    }
    r.record("host", c.host)
    r.record("encodedHost", c.encodedHost)
    r.record("string", c.string)
}
