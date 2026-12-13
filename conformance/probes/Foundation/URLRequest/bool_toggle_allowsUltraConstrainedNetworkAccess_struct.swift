// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_bool_toggle_allowsUltraConstrainedNetworkAccess_struct(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var q = URLRequest(url: u)
    let before = q.allowsUltraConstrainedNetworkAccess
    q.allowsUltraConstrainedNetworkAccess = !before
    r.record("before", before)
    r.record("after", q.allowsUltraConstrainedNetworkAccess)
}
