// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_header_spelling_variant(_ r: Recorder) {
    let url = URL(string: "https://files.example.org/download")!
    let fields = ["accept-ranges": "bytes", "ETAG": "revision", "x-mIXed": "extension", "WWW-authenticate": "Basic"]
    let response = HTTPURLResponse(url: url, statusCode: 206, httpVersion: nil, headerFields: fields)
    r.record("headers", response?.allHeaderFields as? [String: String])
}
