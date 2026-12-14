// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_error_bridge_to_nserror(_ r: Recorder) {
    for (index, error) in [URLError(.badURL), URLError(.timedOut, userInfo: ["marker": "original"])].enumerated() {
        let bridged = error as NSError
        r.record("domain\(index)", bridged.domain)
        r.record("code\(index)", bridged.code)
        r.record("keys\(index)", bridged.userInfo.keys.sorted())
        r.record("marker\(index)", bridged.userInfo["marker"] as? String)
    }
}
