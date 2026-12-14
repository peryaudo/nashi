// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_plain_initializer_variant(_ r: Recorder) {
    let url = URL(string: "https://files.example.org/readme")!
    let values: [(String?, Int, String?)] = [
        ("APPLICATION/JSON", 27, "UTF-16"), (nil, -1, nil), ("", -2, ""),
    ]
    for (index, input) in values.enumerated() {
        let response = URLResponse(url: url, mimeType: input.0, expectedContentLength: input.1, textEncodingName: input.2)
        r.record("url\(index)", response.url?.absoluteString)
        r.record("mime\(index)", response.mimeType)
        r.record("length\(index)", response.expectedContentLength)
        r.record("encoding\(index)", response.textEncodingName)
        r.record("filename\(index)", response.suggestedFilename)
    }
}
