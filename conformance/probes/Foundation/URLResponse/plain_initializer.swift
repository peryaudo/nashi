// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_plain_initializer(_ r: Recorder) {
    let url = URL(string: "https://example.com/a/b.txt")!
    let inputs: [(String?, Int, String?)] = [
        ("text/plain", 12, "utf-8"), (nil, -1, nil), ("TEXT/HTML", 0, "UTF-8"),
        ("", Int.max, ""), ("x", -5, "bogus"),
    ]
    for (index, input) in inputs.enumerated() {
        let response = URLResponse(url: url, mimeType: input.0, expectedContentLength: input.1, textEncodingName: input.2)
        r.record("case\(index)", [
            "url": response.url?.absoluteString as Any, "mime": response.mimeType as Any,
            "length": response.expectedContentLength, "encoding": response.textEncodingName as Any,
            "filename": response.suggestedFilename as Any,
        ])
    }
}
