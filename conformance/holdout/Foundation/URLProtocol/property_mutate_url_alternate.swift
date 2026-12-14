// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_property_mutate_url_alternate(_ r: Recorder) {
    let request = NSMutableURLRequest(url: URL(string: "https://example.invalid/resource")!)
    URLProtocol.setProperty("different", forKey: "memo", in: request)
    let original = request as URLRequest
    var changed = original
    changed.url = URL(string: "https://example.invalid/different")!
    r.record("original", URLProtocol.property(forKey: "memo", in: original) as? String)
    r.record("changed", URLProtocol.property(forKey: "memo", in: changed) as? String)
}
