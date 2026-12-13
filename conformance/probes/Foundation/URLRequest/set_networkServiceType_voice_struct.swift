// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_set_networkServiceType_voice_struct(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var q = URLRequest(url: u)
    q.networkServiceType = .voice
    r.record("raw", q.networkServiceType.rawValue)
}
