// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_plain_mime_filename_extension_additional(_ r: Recorder) {
    let url = URL(string: "https://example.com/a/download")!
    let types = [
        "image/gif", "image/webp", "audio/mpeg", "video/mp4", "application/xml",
        "application/x-nashi-probe", "image/x-nashi-probe",
    ]
    for type in types {
        let response = URLResponse(url: url, mimeType: type, expectedContentLength: -1, textEncodingName: nil)
        r.record(type, response.suggestedFilename)
    }
}
