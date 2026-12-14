// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_plain_copy(_ r: Recorder) {
    let url = URL(string: "https://example.com/a/b.txt")!
    let original = URLResponse(url: url, mimeType: "text/plain", expectedContentLength: 12, textEncodingName: "utf-8")
    guard let copy = original.copy() as? URLResponse else { r.record("copied", false); return }
    r.record("same", original === copy)
    r.record("url", copy.url?.absoluteString)
    r.record("mime", copy.mimeType)
    r.record("length", copy.expectedContentLength)
    r.record("encoding", copy.textEncodingName)
    r.record("filename", copy.suggestedFilename)
}
