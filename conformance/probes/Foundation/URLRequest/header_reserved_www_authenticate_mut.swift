// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_reserved_www_authenticate_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.setValue("Basic", forHTTPHeaderField: "WWW-Authenticate")
    r.record("value", q.value(forHTTPHeaderField: "WWW-Authenticate"))
}
