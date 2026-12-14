// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_class_identity(_ r: Recorder) {
    let url = URL(string: "https://example.com/a/b.txt")!
    let plain = URLResponse(url: url, mimeType: "text/plain", expectedContentLength: 12, textEncodingName: "utf-8")
    let http = HTTPURLResponse(url: url, statusCode: 204, httpVersion: "HTTP/1.1", headerFields: nil)
    r.record("plainClass", NSStringFromClass(URLResponse.self))
    r.record("httpClass", NSStringFromClass(HTTPURLResponse.self))
    r.record("plainExactType", type(of: plain) == URLResponse.self)
    r.record("httpExactType", http.map { type(of: $0) == HTTPURLResponse.self })
}
