// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_version(_ r: Recorder) {
    let url = URL(string: "https://example.com/a/b.txt")!
    let versions: [String?] = [nil, "", "HTTP/1.1", "HTTP/2", "garbage"]
    let headerSets: [[String: String]?] = [nil, [:]]
    for (index, version) in versions.enumerated() {
        r.record("version\(index)", headerSets.map {
            HTTPURLResponse(url: url, statusCode: 200, httpVersion: version, headerFields: $0)?.statusCode
        })
    }
}
