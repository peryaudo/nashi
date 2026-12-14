// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_property_case_sensitive(_ r: Recorder) {
    let request = NSMutableURLRequest(url: URL(string: "https://example.invalid/resource")!)
    URLProtocol.setProperty("lower", forKey: "k", in: request)
    r.record("lower", URLProtocol.property(forKey: "k", in: request as URLRequest) as? String)
    r.record("upper", URLProtocol.property(forKey: "K", in: request as URLRequest) as? String)
}
