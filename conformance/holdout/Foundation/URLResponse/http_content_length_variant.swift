// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_content_length_variant(_ r: Recorder) {
    let url = URL(string: "https://files.example.org/download")!
    let values: [String?] = ["0034", "-1", "-0", "34 bytes", "9223372036854775810", nil]
    r.record("lengths", values.map { value in
        let fields = value.map { ["content-length": $0] }
        return HTTPURLResponse(url: url, statusCode: 206, httpVersion: nil, headerFields: fields)?.expectedContentLength
    })
}
