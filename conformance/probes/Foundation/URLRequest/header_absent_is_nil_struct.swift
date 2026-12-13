// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_absent_is_nil_struct(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var q = URLRequest(url: u)
    r.record("value", q.value(forHTTPHeaderField: "X-None"))
}
