// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_disposition_precedence(_ r: Recorder) {
    let url = URL(string: "https://example.com/download")!
    let fields = [
        "attachment; filename=plain.txt; filename*=UTF-8''caf%C3%A9.txt",
        "attachment; filename*=UTF-8''caf%C3%A9.txt; filename=plain.txt",
    ]
    r.record("filenames", fields.map { field in
        HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil,
                        headerFields: ["Content-Disposition": field])?.suggestedFilename
    })
}
