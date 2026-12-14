// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_header_spelling_isolated(_ r: Recorder) {
    let url = URL(string: "https://example.com/a")!
    let names = [
        "accept", "content-encoding", "content-disposition", "date", "expires", "host",
        "location", "server", "user-agent", "vary", "connection", "transfer-encoding",
        "content-language", "pragma", "age", "allow",
    ]
    for name in names {
        for spelling in [name, name.uppercased()] {
            let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1",
                                           headerFields: [spelling: "sample"])
            r.record(spelling, (response?.allHeaderFields as? [String: String])?.keys.sorted())
        }
    }
}
