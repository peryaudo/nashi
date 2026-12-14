// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_property_remove_present(_ r: Recorder) {
    let request = NSMutableURLRequest(url: URL(string: "https://example.invalid/resource")!)
    URLProtocol.setProperty("initial", forKey: "tag", in: request)
    URLProtocol.setProperty("retained", forKey: "other", in: request)
    URLProtocol.removeProperty(forKey: "tag", in: request)
    r.record("removed", URLProtocol.property(forKey: "tag", in: request as URLRequest) == nil)
    r.record("other", URLProtocol.property(forKey: "other", in: request as URLRequest) as? String)
}
