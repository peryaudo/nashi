// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_property_remove_absent(_ r: Recorder) {
    let request = NSMutableURLRequest(url: URL(string: "https://example.invalid/resource")!)
    URLProtocol.setProperty("keep", forKey: "present", in: request)
    URLProtocol.removeProperty(forKey: "absent", in: request)
    r.record("present", URLProtocol.property(forKey: "present", in: request as URLRequest) as? String)
    r.record("absent", URLProtocol.property(forKey: "absent", in: request as URLRequest) == nil)
}
