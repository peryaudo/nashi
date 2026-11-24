// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_host_set_nil(_ r: Recorder) {
    guard var c = URLComponents(string: "http://example.com/p") else {
        r.record("parsed", false)
        return
    }
    c.host = nil
    r.record("host", c.host)
    r.record("string", c.string)
}
