// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_charset_precedence_variant(_ r: Recorder) {
    let url = URL(string: "https://example.org/index")!
    let fields = [
        "text/html; charset=windows-1252; charset=utf-16",
        "text/html; charset=utf-16; charset=windows-1252",
    ]
    r.record("encodings", fields.map { field in
        HTTPURLResponse(url: url, statusCode: 201, httpVersion: "HTTP/1.1",
                        headerFields: ["Content-Type": field])?.textEncodingName
    })
}
