// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_bridge_anyhashable_base(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let n = NSURLRequest(url: u)
    let h = AnyHashable(n)
    r.record("is_struct", h.base is URLRequest)
    r.record("is_ns", h.base is NSURLRequest)
}
