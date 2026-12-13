// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_timeout_set_zero_other_struct(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    var q = URLRequest(url: u)
    q.timeoutInterval = 0
    r.record("value", String(describing: q.timeoutInterval))
}
