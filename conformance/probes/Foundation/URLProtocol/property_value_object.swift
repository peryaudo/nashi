// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class RequestPropertyProbeObject: NSObject {}

func probe_Foundation_URLProtocol_property_value_object(_ r: Recorder) {
    let request = NSMutableURLRequest(url: URL(string: "https://example.invalid/resource")!)
    let value = RequestPropertyProbeObject()
    URLProtocol.setProperty(value, forKey: "item", in: request)
    let stored = URLProtocol.property(forKey: "item", in: request as URLRequest)
    r.record("present", stored != nil)
    r.record("matches", (stored as? RequestPropertyProbeObject) === value)
}
