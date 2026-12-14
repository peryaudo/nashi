// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_status(_ r: Recorder) {
    let url = URL(string: "https://example.com/a/b.txt")!
    let codes = [-1, 0, 99, 100, 200, 599, 600, 999, 1000, Int.max, Int.min]
    for (index, code) in codes.enumerated() {
        r.record("case\(index)", HTTPURLResponse(url: url, statusCode: code, httpVersion: "HTTP/1.1", headerFields: nil)?.statusCode)
    }
}
