// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_bool_toggle_allowsPersistentDNS_other_struct(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    var q = URLRequest(url: u)
    q.allowsPersistentDNS = !q.allowsPersistentDNS
    q.allowsPersistentDNS = !q.allowsPersistentDNS
    r.record("value", q.allowsPersistentDNS)
}
