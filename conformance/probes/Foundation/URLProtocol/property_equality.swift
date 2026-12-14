// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_property_equality(_ r: Recorder) {
    let request = NSMutableURLRequest(url: URL(string: "https://example.invalid/resource")!)
    let plain = NSMutableURLRequest(url: request.url!)
    URLProtocol.setProperty("marker", forKey: "item", in: request)
    r.record("valueEqual", (plain as URLRequest) == (request as URLRequest))
    r.record("objectEqual", plain.isEqual(request))
    r.record("objectHashEqual", plain.hash == request.hash)
}
