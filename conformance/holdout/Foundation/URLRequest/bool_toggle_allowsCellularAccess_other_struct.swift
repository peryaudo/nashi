// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_bool_toggle_allowsCellularAccess_other_struct(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    var q = URLRequest(url: u)
    q.allowsCellularAccess = !q.allowsCellularAccess
    q.allowsCellularAccess = !q.allowsCellularAccess
    r.record("value", q.allowsCellularAccess)
}
