// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Delegate: NSObject, URLSessionTaskDelegate {
    func urlSession(_ session: URLSession, task: URLSessionTask, needNewBodyStreamFrom offset: Int64, completionHandler: @escaping @Sendable (InputStream?) -> Void) {}
}

func probe_Foundation_URLSession_compile_URLSessionTaskDelegate_task_needNewBodyStreamFrom_completionHandler(_ r: Recorder) {
    let _: any URLSessionTaskDelegate = Delegate()
    r.record("compiled", true)
}
