// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_default_networkServiceType_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    r.record("raw", q.networkServiceType.rawValue)
    r.record("is_default", q.networkServiceType == .default)
}
