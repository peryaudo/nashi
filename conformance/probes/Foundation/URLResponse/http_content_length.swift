// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_content_length(_ r: Recorder) {
    let url = URL(string: "https://example.com/a/b.txt")!
    let fields: [String?] = ["0", "12", " 12 ", "+12", "-3", "12abc", "9223372036854775807", "9223372036854775808", "", nil]
    r.record("lengths", fields.map { field in
        HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: field.map { ["Content-Length": $0] })?.expectedContentLength
    })
}
