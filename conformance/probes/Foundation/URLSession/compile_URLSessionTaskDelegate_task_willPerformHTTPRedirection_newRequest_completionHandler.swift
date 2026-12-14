// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Delegate: NSObject, URLSessionTaskDelegate {
    func urlSession(_ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse, newRequest request: URLRequest, completionHandler: @escaping @Sendable (URLRequest?) -> Void) {}
}

func probe_Foundation_URLSession_compile_URLSessionTaskDelegate_task_willPerformHTTPRedirection_newRequest_completionHandler(_ r: Recorder) {
    let _: any URLSessionTaskDelegate = Delegate()
    r.record("compiled", true)
}
