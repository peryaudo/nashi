// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_standard_header_spelling(_ r: Recorder) {
    let url = URL(string: "https://example.com/a/b.txt")!
    let names = [
        "accept", "content-encoding", "content-disposition", "date", "expires", "host",
        "location", "server", "user-agent", "vary", "connection", "transfer-encoding",
        "content-language", "pragma", "age", "allow",
    ]
    let spellings = ["lowercase": names, "uppercase": names.map { $0.uppercased() }]
    for (label, inputNames) in spellings {
        let fields = Dictionary(uniqueKeysWithValues: zip(inputNames, names))
        let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: fields)
        let headers = response?.allHeaderFields as? [String: String]
        r.record(label, headers)
    }
}
