// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_property_mutate_url(_ r: Recorder) {
    let request = NSMutableURLRequest(url: URL(string: "https://example.invalid/resource")!)
    URLProtocol.setProperty("initial", forKey: "tag", in: request)
    let original = request as URLRequest
    var changed = original
    changed.url = URL(string: "https://example.invalid/initial")!
    r.record("original", URLProtocol.property(forKey: "tag", in: original) as? String)
    r.record("changed", URLProtocol.property(forKey: "tag", in: changed) as? String)
}
