// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Delegate: NSObject, URLSessionDataDelegate {
    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, willCacheResponse proposedResponse: CachedURLResponse, completionHandler: @escaping @Sendable (CachedURLResponse?) -> Void) {}
}

func probe_Foundation_URLSession_compile_URLSessionDataDelegate_dataTask_willCacheResponse_completionHandler(_ r: Recorder) {
    let _: any URLSessionDataDelegate = Delegate()
    r.record("compiled", true)
}
