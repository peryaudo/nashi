// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_init_empty_then_build(_ r: Recorder) {
    var c = URLComponents()
    c.scheme = "https"
    c.host = "example.com"
    c.path = "/index.html"
    r.record("string", c.string)
}
