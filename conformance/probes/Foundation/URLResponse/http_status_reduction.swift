// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_status_reduction(_ r: Recorder) {
    let url = URL(string: "https://example.com/a/b.txt")!
    for code in [1023, 1024, 1025, 2047, 2048, -2, -1024, -1025] {
        let response = HTTPURLResponse(url: url, statusCode: code, httpVersion: "HTTP/1.1", headerFields: nil)
        r.record(String(code), response?.statusCode)
    }
}
