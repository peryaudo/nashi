// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_add_appends_struct(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var q = URLRequest(url: u)
    q.addValue("a", forHTTPHeaderField: "Accept")
    q.addValue("b", forHTTPHeaderField: "Accept")
    r.record("value", q.value(forHTTPHeaderField: "Accept"))
}
