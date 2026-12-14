// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_header_spelling_lookup_case(_ r: Recorder) {
    let url = URL(string: "https://example.com/download")!
    let names = [
        "accept", "allow", "etag", "if-match",
        "www-authenticate", "x-nashi-unregistered",
    ]
    for name in names {
        for (input, query) in [(name, name.uppercased()), (name.uppercased(), name)] {
            let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1",
                                           headerFields: [input: "v"])
            r.record(input + ".keys", (response?.allHeaderFields as? [String: String])?.keys.sorted())
            r.record(input + ".lookup", response?.value(forHTTPHeaderField: query) == "v")
        }
    }
}
