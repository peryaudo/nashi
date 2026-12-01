// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_q2_own_queue(_ r: Recorder) {
    final class Box: @unchecked Sendable {
        let lock = NSLock()
        var calls = 0
        var sameThread: [Bool] = []
        var poster: Thread?
        func called() {
            lock.lock()
            calls += 1
            sameThread.append(Thread.current === poster)
            lock.unlock()
        }
        func read() -> (Int, [Bool]) {
            lock.lock()
            defer { lock.unlock() }
            return (calls, sameThread)
        }
    }
    let box = Box()
    box.poster = Thread.current
    let queue = OperationQueue()
    queue.maxConcurrentOperationCount = 1
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.q2_own_queue.A")
    let token = center.addObserver(forName: name, object: nil, queue: queue) { _ in box.called() }
    center.post(name: name, object: nil)
    let (callsAtReturn, _) = box.read()
    queue.waitUntilAllOperationsAreFinished()
    let (calls, sameThread) = box.read()
    center.removeObserver(token)
    r.record("called_when_post_returned", callsAtReturn > 0)
    r.record("calls_after_wait", calls)
    r.record("ran_on_posting_thread", sameThread)
}
