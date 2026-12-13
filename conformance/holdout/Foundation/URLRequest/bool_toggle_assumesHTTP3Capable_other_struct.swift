// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_bool_toggle_assumesHTTP3Capable_other_struct(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    var q = URLRequest(url: u)
    q.assumesHTTP3Capable = !q.assumesHTTP3Capable
    q.assumesHTTP3Capable = !q.assumesHTTP3Capable
    r.record("value", q.assumesHTTP3Capable)
}
