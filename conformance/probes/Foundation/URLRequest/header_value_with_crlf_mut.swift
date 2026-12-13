// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_value_with_crlf_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.setValue("a\r\nb", forHTTPHeaderField: "X-C")
    r.record("value", q.value(forHTTPHeaderField: "X-C"))
}
