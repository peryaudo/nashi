// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_plain_mime_filename_extension(_ r: Recorder) {
    let url = URL(string: "https://example.com/a/b")!
    let types = ["text/css", "image/jpeg", "application/pdf", "application/zip", "text/csv", "x/y"]
    for type in types {
        let response = URLResponse(url: url, mimeType: type, expectedContentLength: -1, textEncodingName: nil)
        r.record(type, response.suggestedFilename)
    }
}
