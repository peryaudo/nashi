// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_timeout_set_infinity_struct(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var q = URLRequest(url: u)
    q.timeoutInterval = Double.infinity
    r.record("value", String(describing: q.timeoutInterval))
}
