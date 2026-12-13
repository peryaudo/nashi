// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_set_networkServiceType_callSignaling_other_struct(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    var q = URLRequest(url: u)
    q.networkServiceType = .callSignaling
    r.record("raw", q.networkServiceType.rawValue)
}
