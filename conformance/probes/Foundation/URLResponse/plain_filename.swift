// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_plain_filename(_ r: Recorder) {
    let urls = [
        "https://example.com/a/b.txt", "https://example.com/a/b", "https://example.com/",
        "https://example.com", "https://example.com/a/", "file:///tmp/x.json", "data:,hello",
        "https://exa%20mple.com/", "https://example.com/%E2%9C%93.txt",
        "https://example.com/a:b", "https://example.com/.hidden",
    ]
    let types: [String?] = ["text/html", "text/plain", "application/json", "image/png", "application/octet-stream", nil]
    for (index, source) in urls.enumerated() {
        let url = URL(string: source)!
        r.record("url\(index)", types.map {
            URLResponse(url: url, mimeType: $0, expectedContentLength: -1, textEncodingName: nil).suggestedFilename
        })
    }
}
