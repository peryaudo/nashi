// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_header_types(_ r: Recorder) {
    let url = URL(string: "https://example.com/a/b.txt")!
    let fields = [
        "content-type": "text/html", "CONTENT-LENGTH": "12", "etag": "tag", "x-custom-thing": "1",
        "X-UPPER": "2", "www-authenticate": "3", "set-cookie": "4", "last-modified": "5",
        "cache-control": "6", "content-md5": "7", "te": "8", "dnt": "9", "my_header": "10",
        "a-b-c": "11", "x": "12", "": "13", "Has Space": "14",
    ]
    guard let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: fields) else { r.record("created", false); return }
    let headers = response.allHeaderFields
    r.record("count", headers.count)
    r.record("stringKeys", headers.keys.allSatisfy { $0.base is String })
    r.record("stringValues", headers.values.allSatisfy { $0 is String })
}
