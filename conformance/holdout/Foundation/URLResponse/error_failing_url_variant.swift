// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_error_failing_url_variant(_ r: Recorder) {
    let url = URL(string: "https://files.example.org/file")!
    let inputs: [[String: Any]] = [
        [NSURLErrorFailingURLErrorKey: url, NSURLErrorFailingURLStringErrorKey: "separate"],
        [NSURLErrorFailingURLErrorKey: 17, NSURLErrorFailingURLStringErrorKey: url.absoluteString],
    ]
    for (index, info) in inputs.enumerated() {
        let error = URLError(.cannotFindHost, userInfo: info)
        r.record("case\(index)", [error.failingURL?.absoluteString, error.failureURLString])
    }
}
