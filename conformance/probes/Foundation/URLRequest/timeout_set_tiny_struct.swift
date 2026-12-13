// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_timeout_set_tiny_struct(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var q = URLRequest(url: u)
    q.timeoutInterval = 1e-9
    r.record("value", String(describing: q.timeoutInterval))
}
