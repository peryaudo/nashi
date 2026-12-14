// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_equivalence_escaped_components(_ r: Recorder) {
    let literal = URLRequest(url: URL(string: "https://example.invalid/feed?q=feed")!)
    let variants = [
        ("path", "https://example.invalid/%66eed?q=feed"),
        ("query", "https://example.invalid/feed?q=%66eed"),
        ("host", "https://%65xample.invalid/feed?q=feed")
    ]
    for (component, address) in variants {
        let escaped = URLRequest(url: URL(string: address)!)
        r.record(component, URLProtocol.requestIsCacheEquivalent(literal, to: escaped))
    }
}
