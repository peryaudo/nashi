// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_default_networkServiceType_struct_other(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    let q = URLRequest(url: u)
    r.record("raw", q.networkServiceType.rawValue)
    r.record("is_default", q.networkServiceType == .default)
}
