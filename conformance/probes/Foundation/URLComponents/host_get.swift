// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_host_get(_ r: Recorder) {
    guard let c = URLComponents(string: "http://example.com:80/p") else {
        r.record("parsed", false)
        return
    }
    r.record("host", c.host)
}
