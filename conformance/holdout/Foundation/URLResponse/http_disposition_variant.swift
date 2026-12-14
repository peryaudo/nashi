// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_disposition_variant(_ r: Recorder) {
    let url = URL(string: "https://files.example.org/a")!
    let values = [
        #"inline; filename="folder/notes.csv""#, "attachment; filename*=UTF-8''caf%C3%A9.csv",
        #"attachment; filename=".""#, #"attachment; filename="a\"b.csv""#,
    ]
    r.record("filenames", values.map {
        HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: [
            "content-disposition": $0, "content-type": "text/csv",
        ])?.suggestedFilename
    })
}
