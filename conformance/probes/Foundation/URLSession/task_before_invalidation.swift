// SPDX-License-Identifier: Apache-2.0
import Dispatch
import Foundation
import ProbeKit

private final class InvalidationObserver: NSObject, URLSessionTaskDelegate, @unchecked Sendable {
    let completed = DispatchSemaphore(value: 0)
    let invalidated = DispatchSemaphore(value: 0)
    let recorder: Recorder

    init(_ recorder: Recorder) { self.recorder = recorder }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: (any Error)?) {
        recorder.record("cancelCode", error.map { ($0 as NSError).code })
        completed.signal()
    }

    func urlSession(_ session: URLSession, didBecomeInvalidWithError error: (any Error)?) {
        recorder.record("invalidationCode", error.map { ($0 as NSError).code })
        invalidated.signal()
    }
}

func probe_Foundation_URLSession_task_before_invalidation(_ r: Recorder) {
    let observer = InvalidationObserver(r)
    let session = URLSession(configuration: .ephemeral, delegate: observer, delegateQueue: nil)
    let url = URL(string: "nashi-invalidation-fixture://fixture.invalid/task")!
    let task = session.dataTask(with: url)
    r.record("createdState", task.state.rawValue)
    session.invalidateAndCancel()
    precondition(observer.completed.wait(timeout: .now() + .milliseconds(220)) == .success)
    precondition(observer.invalidated.wait(timeout: .now() + .milliseconds(220)) == .success)
    r.record("finalState", task.state.rawValue)
}
