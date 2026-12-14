// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_property_copies_alternate(_ r: Recorder) {
    let request = NSMutableURLRequest(url: URL(string: "https://example.invalid/resource")!)
    URLProtocol.setProperty("different", forKey: "memo", in: request)
    let immutable = request.copy() as! NSURLRequest
    let mutable = request.mutableCopy() as! NSMutableURLRequest
    r.record("bridge", URLProtocol.property(forKey: "memo", in: request as URLRequest) as? String)
    r.record("copy", URLProtocol.property(forKey: "memo", in: immutable as URLRequest) as? String)
    r.record("mutableCopy", URLProtocol.property(forKey: "memo", in: mutable as URLRequest) as? String)
}
