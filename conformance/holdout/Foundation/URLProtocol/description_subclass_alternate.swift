// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class AlternateDescriptionProbeProtocol: URLProtocol {}

func probe_Foundation_URLProtocol_description_subclass_alternate(_ r: Recorder) {
    let request = URLRequest(url: URL(string: "nashi-test://other.invalid/descriptor")!)
    let instance = AlternateDescriptionProbeProtocol(request: request, cachedResponse: nil, client: nil)
    let description = instance.description.replacingOccurrences(
        of: "0x[0-9a-fA-F]+", with: "<address>", options: .regularExpression
    )
    r.record("description", description)
}
