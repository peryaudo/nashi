// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_dataTask_with_url_completionHandler(_ r: Recorder) {
    func check(_ value: URLSession, _ url: URL, _ completionHandler: @escaping @Sendable (Data?, URLResponse?, (any Error)?) -> Void) {
        let _: URLSessionDataTask = value.dataTask(with: url, completionHandler: completionHandler)
    }
    _ = check
    r.record("compiled", true)
}
