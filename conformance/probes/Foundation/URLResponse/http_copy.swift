// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_copy(_ r: Recorder) {
    let url = URL(string: "https://example.com/a/b.txt")!
    guard let original = HTTPURLResponse(url: url, statusCode: 206, httpVersion: "HTTP/1.1", headerFields: ["Content-Type": "text/plain; charset=utf-8", "Content-Length": "12", "X-Test": "probe"]) else { r.record("created", false); return }
    guard let copy = original.copy() as? HTTPURLResponse else { r.record("copied", false); return }
    r.record("same", original === copy)
    r.record("url", copy.url?.absoluteString)
    r.record("mime", copy.mimeType)
    r.record("length", copy.expectedContentLength)
    r.record("encoding", copy.textEncodingName)
    r.record("filename", copy.suggestedFilename)
    r.record("status", copy.statusCode)
    r.record("headers", copy.allHeaderFields as? [String: String])
}
