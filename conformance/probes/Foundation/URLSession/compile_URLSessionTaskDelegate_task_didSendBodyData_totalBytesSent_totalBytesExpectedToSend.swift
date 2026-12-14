// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Delegate: NSObject, URLSessionTaskDelegate {
    func urlSession(_ session: URLSession, task: URLSessionTask, didSendBodyData bytesSent: Int64, totalBytesSent: Int64, totalBytesExpectedToSend: Int64) {}
}

func probe_Foundation_URLSession_compile_URLSessionTaskDelegate_task_didSendBodyData_totalBytesSent_totalBytesExpectedToSend(_ r: Recorder) {
    let _: any URLSessionTaskDelegate = Delegate()
    r.record("compiled", true)
}
