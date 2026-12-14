// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Delegate: NSObject, URLSessionDownloadDelegate {
    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didWriteData bytesWritten: Int64, totalBytesWritten: Int64, totalBytesExpectedToWrite: Int64) {}
    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {}
}

func probe_Foundation_URLSession_compile_URLSessionDownloadDelegate_downloadTask_didWriteData_totalBytesWritten_totalBytesExpectedToWrite(_ r: Recorder) {
    let _: any URLSessionDownloadDelegate = Delegate()
    r.record("compiled", true)
}
