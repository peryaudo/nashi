// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_initializer_variant(_ r: Recorder) {
    let url = URL(string: "https://files.example.org/download")!
    let codes = [-2, 98, 101, 418, 598, 601, 998, 1002]
    r.record("statuses", codes.map {
        HTTPURLResponse(url: url, statusCode: $0, httpVersion: "HTTP/3", headerFields: [:])?.statusCode
    })
}
