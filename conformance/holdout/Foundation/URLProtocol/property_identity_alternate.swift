// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_property_identity_alternate(_ r: Recorder) {
    let request = NSMutableURLRequest(url: URL(string: "https://other.invalid/identity")!)
    let value = NSMutableString(string: "different")
    URLProtocol.setProperty(value, forKey: "memo", in: request)
    let stored = URLProtocol.property(forKey: "memo", in: request as URLRequest)
    r.record("sameObject", stored.map { ($0 as AnyObject) === value })
    r.record("equalValue", (stored as? NSString)?.isEqual(value))
}
