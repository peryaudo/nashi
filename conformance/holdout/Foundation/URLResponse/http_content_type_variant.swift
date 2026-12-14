// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_content_type_variant(_ r: Recorder) {
    let url = URL(string: "https://files.example.org/a.svg")!
    let values: [String?] = [#"Image/SVG+XML; CHARSET="UTF-16""#, #"text/css; CHARSET="a;b""#, "not/a; charset=", nil]
    for (index, value) in values.enumerated() {
        let fields = value.map { ["content-type": $0] }
        let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: fields)
        r.record("case\(index)", [response?.mimeType, response?.textEncodingName])
    }
}
