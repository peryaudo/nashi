// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_property_overwrite(_ r: Recorder) {
    let request = NSMutableURLRequest(url: URL(string: "https://example.invalid/resource")!)
    URLProtocol.setProperty("first", forKey: "item", in: request)
    URLProtocol.setProperty("second", forKey: "item", in: request)
    r.record("value", URLProtocol.property(forKey: "item", in: request as URLRequest) as? String)
}
