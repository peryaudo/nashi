// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_shared_identity(_ r: Recorder) {
    let session = URLSession.shared
    r.record("sameSession", session === URLSession.shared)
    r.record("delegate", session.delegate != nil)
    r.record("sameQueue", session.delegateQueue === session.delegateQueue)
    r.record("onMainQueue", session.delegateQueue === OperationQueue.main)
    r.record("queueWidth", session.delegateQueue.maxConcurrentOperationCount)
}
