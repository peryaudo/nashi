// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_description_base(_ r: Recorder) {
    let request = URLRequest(url: URL(string: "https://example.invalid/base")!)
    let instance = URLProtocol(request: request, cachedResponse: nil, client: nil)
    let description = instance.description.replacingOccurrences(
        of: "0x[0-9a-fA-F]+", with: "<address>", options: .regularExpression
    )
    r.record("description", description)
}
