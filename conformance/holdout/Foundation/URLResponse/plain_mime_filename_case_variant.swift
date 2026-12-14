// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_plain_mime_filename_case_variant(_ r: Recorder) {
    let url = URL(string: "https://example.com/attachment")!
    let types = [
        "image/jpeg", "image/svg+xml", "text/markdown", "x/y",
    ]
    for type in types {
        for spelling in [type, type.uppercased()] {
            let response = URLResponse(url: url, mimeType: spelling,
                                       expectedContentLength: -1, textEncodingName: nil)
            r.record(spelling, response.suggestedFilename)
        }
    }
}
