// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Delegate: NSObject, URLSessionDelegate {
    func urlSessionDidFinishEvents(forBackgroundURLSession session: URLSession) {}
}

func probe_Foundation_URLSession_compile_URLSessionDelegate_DidFinishEvents_forBackgroundURLSession(_ r: Recorder) {
    let _: any URLSessionDelegate = Delegate()
    r.record("compiled", true)
}
