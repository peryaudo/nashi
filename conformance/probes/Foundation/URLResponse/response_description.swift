// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_response_description(_ r: Recorder) {
    let url = URL(string: "https://example.com/a/b.txt")!
    let plain = URLResponse(url: url, mimeType: "text/plain", expectedContentLength: 12, textEncodingName: "utf-8")
    let missing = URLResponse(url: url, mimeType: nil, expectedContentLength: -1, textEncodingName: nil)
    let http = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: ["X-Test": "one"])
    for (index, response) in ([plain, missing, http] as [URLResponse?]).enumerated() {
        r.record("case\(index)", response?.description.replacingOccurrences(
            of: "0x[0-9A-Fa-f]+", with: "<address>", options: .regularExpression))
    }
}
