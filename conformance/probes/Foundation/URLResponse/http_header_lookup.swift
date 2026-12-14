// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_header_lookup(_ r: Recorder) {
    let url = URL(string: "https://example.com/a/b.txt")!
    let fields = ["Content-Type": "text/html", "X-Spaces": "  padded  ", "X-Empty": ""]
    let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: fields)
    let names = ["content-type", "CONTENT-TYPE", "Content-Type", "content-typ", "", " content-type", "x-spaces", "x-empty"]
    r.record("lookups", names.map { response?.value(forHTTPHeaderField: $0) })
}
