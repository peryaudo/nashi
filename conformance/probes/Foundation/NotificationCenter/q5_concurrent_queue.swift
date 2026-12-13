// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_q5_concurrent_queue(_ r: Recorder) {
    final class Box: @unchecked Sendable {
        let lock = NSLock()
        var calls = 0
        func called() { lock.lock(); calls += 1; lock.unlock() }
        func read() -> Int { lock.lock(); defer { lock.unlock() }; return calls }
    }
    let box = Box()
    let queue = OperationQueue()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.q5_concurrent_queue.A")
    let t1 = center.addObserver(forName: name, object: nil, queue: queue) { _ in box.called() }
    let t2 = center.addObserver(forName: name, object: nil, queue: queue) { _ in box.called() }
    center.post(name: name, object: nil)
    let atReturn = box.read()
    queue.waitUntilAllOperationsAreFinished()
    r.record("both_ran_when_post_returned", atReturn == 2)
    r.record("calls_after_wait", box.read())
    center.removeObserver(t1)
    center.removeObserver(t2)
}
