// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_bool_toggle_requiresDNSSECValidation_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    let before = q.requiresDNSSECValidation
    q.requiresDNSSECValidation = !before
    r.record("before", before)
    r.record("after", q.requiresDNSSECValidation)
}
