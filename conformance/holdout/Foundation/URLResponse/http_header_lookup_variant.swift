// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_header_lookup_variant(_ r: Recorder) {
    let url = URL(string: "https://files.example.org/download")!
    let fields = ["X-cAsE": " original ", "Cache-Control": ""]
    let response = HTTPURLResponse(url: url, statusCode: 201, httpVersion: nil, headerFields: fields)
    let keys = ["X-cAsE", "x-case", "X-CASE", "X-case ", "cache-control", "x-missing"]
    r.record("lookups", keys.map { response?.value(forHTTPHeaderField: $0) })
}
