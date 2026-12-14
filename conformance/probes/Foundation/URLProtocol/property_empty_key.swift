// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_property_empty_key(_ r: Recorder) {
    let request = NSMutableURLRequest(url: URL(string: "https://example.invalid/resource")!)
    URLProtocol.setProperty("empty", forKey: "", in: request)
    r.record("value", URLProtocol.property(forKey: "", in: request as URLRequest) as? String)
}
