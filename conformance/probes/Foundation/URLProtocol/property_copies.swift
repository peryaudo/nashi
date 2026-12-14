// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_property_copies(_ r: Recorder) {
    let request = NSMutableURLRequest(url: URL(string: "https://example.invalid/resource")!)
    URLProtocol.setProperty("initial", forKey: "tag", in: request)
    let immutable = request.copy() as! NSURLRequest
    let mutable = request.mutableCopy() as! NSMutableURLRequest
    r.record("bridge", URLProtocol.property(forKey: "tag", in: request as URLRequest) as? String)
    r.record("copy", URLProtocol.property(forKey: "tag", in: immutable as URLRequest) as? String)
    r.record("mutableCopy", URLProtocol.property(forKey: "tag", in: mutable as URLRequest) as? String)
}
