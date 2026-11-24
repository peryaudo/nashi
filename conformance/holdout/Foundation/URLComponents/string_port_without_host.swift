// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_string_port_without_host(_ r: Recorder) {
    var c = URLComponents()
    c.port = 80
    r.record("string", c.string)
    r.record("host", c.host)
}
