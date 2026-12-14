// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_disposition_precedence_variant(_ r: Recorder) {
    let url = URL(string: "https://example.org/export")!
    let fields = [
        "inline; filename=fallback.csv; filename*=UTF-8''%C3%A9t%C3%A9.csv",
        "inline; filename*=UTF-8''%C3%A9t%C3%A9.csv; filename=fallback.csv",
    ]
    r.record("filenames", fields.map { field in
        HTTPURLResponse(url: url, statusCode: 201, httpVersion: "HTTP/1.1",
                        headerFields: ["Content-Disposition": field])?.suggestedFilename
    })
}
