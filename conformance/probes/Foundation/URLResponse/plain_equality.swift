// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_plain_equality(_ r: Recorder) {
    let url = URL(string: "https://example.com/a/b.txt")!
    func response(_ url: URL, _ mime: String?, _ length: Int, _ encoding: String?) -> URLResponse {
        URLResponse(url: url, mimeType: mime, expectedContentLength: length, textEncodingName: encoding)
    }
    let baseline = URLResponse(url: url, mimeType: "text/plain", expectedContentLength: 12, textEncodingName: "utf-8")
    let variants = [
        response(url, "text/plain", 12, "utf-8"),
        response(URL(string: "https://example.com/other.txt")!, "text/plain", 12, "utf-8"),
        response(url, "text/html", 12, "utf-8"), response(url, "text/plain", 13, "utf-8"),
        response(url, "text/plain", 12, "ascii"),
    ]
    for (index, other) in variants.enumerated() {
        r.record("case\(index)", [baseline == other, baseline.isEqual(other), baseline.hash == other.hash])
    }
}
