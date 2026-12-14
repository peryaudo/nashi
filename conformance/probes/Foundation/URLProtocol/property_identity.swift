// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_property_identity(_ r: Recorder) {
    let request = NSMutableURLRequest(url: URL(string: "https://example.invalid/resource")!)
    let value = NSMutableString(string: "initial")
    URLProtocol.setProperty(value, forKey: "tag", in: request)
    let stored = URLProtocol.property(forKey: "tag", in: request as URLRequest)
    r.record("sameObject", stored.map { ($0 as AnyObject) === value })
    r.record("equalValue", (stored as? NSString)?.isEqual(value))
}
