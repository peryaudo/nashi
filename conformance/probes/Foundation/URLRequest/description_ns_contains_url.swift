// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_description_ns_contains_url(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let n = NSURLRequest(url: u)
    r.record("contains_url", n.description.contains("https://example.com/a"))
    r.record("starts_with_lt", n.description.hasPrefix("<"))
}
