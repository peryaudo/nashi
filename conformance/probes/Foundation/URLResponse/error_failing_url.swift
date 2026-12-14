// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_error_failing_url(_ r: Recorder) {
    let url = URL(string: "https://example.com/a/b.txt")!
    let inputs: [[String: Any]] = [
        [:], [NSURLErrorFailingURLErrorKey: url],
        [NSURLErrorFailingURLErrorKey: url.absoluteString],
        [NSURLErrorFailingURLStringErrorKey: "different"],
        [NSURLErrorFailingURLErrorKey: url, NSURLErrorFailingURLStringErrorKey: "different"],
        [NSURLErrorFailingURLStringErrorKey: 17],
    ]
    for (index, userInfo) in inputs.enumerated() {
        let error = URLError(.timedOut, userInfo: userInfo)
        r.record("case\(index)", [error.failingURL?.absoluteString, error.failureURLString])
    }
}
