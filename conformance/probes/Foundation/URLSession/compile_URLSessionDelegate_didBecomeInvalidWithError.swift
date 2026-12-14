// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Delegate: NSObject, URLSessionDelegate {
    func urlSession(_ session: URLSession, didBecomeInvalidWithError error: (any Error)?) {}
}

func probe_Foundation_URLSession_compile_URLSessionDelegate_didBecomeInvalidWithError(_ r: Recorder) {
    let _: any URLSessionDelegate = Delegate()
    r.record("compiled", true)
}
