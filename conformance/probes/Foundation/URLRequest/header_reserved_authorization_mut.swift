// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_reserved_authorization_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.setValue("Basic abc", forHTTPHeaderField: "Authorization")
    r.record("value", q.value(forHTTPHeaderField: "Authorization"))
}
