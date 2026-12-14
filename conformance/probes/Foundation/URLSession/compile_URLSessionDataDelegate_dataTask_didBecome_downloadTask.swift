// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Delegate: NSObject, URLSessionDataDelegate {
    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didBecome downloadTask: URLSessionDownloadTask) {}
}

func probe_Foundation_URLSession_compile_URLSessionDataDelegate_dataTask_didBecome_downloadTask(_ r: Recorder) {
    let _: any URLSessionDataDelegate = Delegate()
    r.record("compiled", true)
}
