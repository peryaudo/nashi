// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Delegate: NSObject, URLSessionDownloadDelegate {
    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {}
}

func probe_Foundation_URLSession_compile_URLSessionDownloadDelegate_downloadTask_didFinishDownloadingTo(_ r: Recorder) {
    let _: any URLSessionDownloadDelegate = Delegate()
    r.record("compiled", true)
}
