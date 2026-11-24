// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_init_empty_defaults(_ r: Recorder) {
    let c = URLComponents()
    r.record("scheme", c.scheme)
    r.record("user", c.user)
    r.record("password", c.password)
    r.record("host", c.host)
    r.record("port", c.port)
    r.record("path", c.path)
    r.record("query", c.query)
    r.record("fragment", c.fragment)
    r.record("queryItemsIsNil", c.queryItems == nil)
}
