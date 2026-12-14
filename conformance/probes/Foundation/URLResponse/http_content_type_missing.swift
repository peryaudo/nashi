// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_content_type_missing(_ r: Recorder) {
    let urls = [
        "https://example.com/a/b.txt", "https://example.com/a/b", "https://example.com/",
        "https://example.com", "https://example.com/a/", "file:///tmp/x.json", "data:,hello",
        "https://exa%20mple.com/", "https://example.com/%E2%9C%93.txt",
        "https://example.com/a:b", "https://example.com/.hidden",
    ]
    for (index, source) in urls.enumerated() {
        let url = URL(string: source)!
        let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: nil)
        r.record("case\(index)", [response?.mimeType, response?.textEncodingName])
    }
}
