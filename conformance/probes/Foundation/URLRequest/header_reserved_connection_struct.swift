// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_reserved_connection_struct(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var q = URLRequest(url: u)
    q.setValue("close", forHTTPHeaderField: "Connection")
    r.record("value", q.value(forHTTPHeaderField: "Connection"))
}
