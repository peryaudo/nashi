// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_eq_isEqual_non_request(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let n = NSURLRequest(url: u)
    r.record("string", n.isEqual("x"))
    r.record("nil", n.isEqual(nil))
    r.record("url", n.isEqual(u))
}
