// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_plain_filename_variant(_ r: Recorder) {
    let urls = ["https://files.example.org/", "https://files.example.org/caf%C3%A9", "https://files.example.org/a:b/"]
    r.record("filenames", urls.map {
        URLResponse(url: URL(string: $0)!, mimeType: "image/jpeg", expectedContentLength: 42, textEncodingName: nil).suggestedFilename
    })
}
