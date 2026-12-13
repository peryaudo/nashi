// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_body_empty_data_struct(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var q = URLRequest(url: u)
    q.httpBody = Data()
    r.record("is_nil", q.httpBody == nil)
    r.record("count", q.httpBody?.count)
}
