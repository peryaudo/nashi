// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_bridge_anyhashable_equal(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let n = NSURLRequest(url: u)
    let q = URLRequest(url: u)
    r.record("equal", AnyHashable(n) == AnyHashable(q))
}
