// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_charset_precedence(_ r: Recorder) {
    let url = URL(string: "https://example.com/document")!
    let fields = [
        "text/plain; charset=UTF-8; charset=ISO-8859-1",
        "text/plain; charset=ISO-8859-1; charset=UTF-8",
    ]
    r.record("encodings", fields.map { field in
        HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil,
                        headerFields: ["Content-Type": field])?.textEncodingName
    })
}
