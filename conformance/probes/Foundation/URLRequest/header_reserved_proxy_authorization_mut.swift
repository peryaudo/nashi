// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_reserved_proxy_authorization_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.setValue("x", forHTTPHeaderField: "Proxy-Authorization")
    r.record("value", q.value(forHTTPHeaderField: "Proxy-Authorization"))
}
