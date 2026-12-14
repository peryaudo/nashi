// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_equality(_ r: Recorder) {
    let url = URL(string: "https://example.com/a/b.txt")!
    let headers = ["Content-Type": "text/plain; charset=utf-8", "Content-Length": "12", "X-Test": "a"]
    guard let baseline = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: headers) else { r.record("created", false); return }
    var otherHeaders = headers
    otherHeaders["X-Test"] = "b"
    let variants: [URLResponse?] = [
        HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: headers), HTTPURLResponse(url: url, statusCode: 201, httpVersion: "HTTP/1.1", headerFields: headers), HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: otherHeaders),
        HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/2", headerFields: headers),
        URLResponse(url: url, mimeType: "text/plain", expectedContentLength: 12, textEncodingName: "utf-8"),
    ]
    for (index, other) in variants.enumerated() {
        r.record("case\(index)", other.map { [baseline == $0, baseline.isEqual($0), baseline.hash == $0.hash] })
    }
}
