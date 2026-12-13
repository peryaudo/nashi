// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_copy_keeps_all_properties(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let m = NSMutableURLRequest(url: u, cachePolicy: .returnCacheDataElseLoad, timeoutInterval: 11)
    m.httpMethod = "PUT"
    m.networkServiceType = .video
    m.allowsCellularAccess = false
    m.mainDocumentURL = URL(string: "https://example.com/main")
    m.httpBody = Data([5])
    let c = m.copy() as! NSURLRequest
    r.record("equal", c.isEqual(m))
    r.record("policy", c.cachePolicy.rawValue)
    r.record("timeout", c.timeoutInterval)
    r.record("method", c.httpMethod)
    r.record("service", c.networkServiceType.rawValue)
    r.record("cellular", c.allowsCellularAccess)
    r.record("main", c.mainDocumentURL?.absoluteString)
    r.record("body", c.httpBody.map { [UInt8]($0) })
}
