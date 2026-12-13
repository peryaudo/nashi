// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_q3_queue_and_no_queue_other(_ r: Recorder) {
    final class Box: @unchecked Sendable {
        let lock = NSLock()
        var direct = 0
        var queued = 0
        func add(queued isQueued: Bool) {
            lock.lock()
            if isQueued { queued += 1 } else { direct += 1 }
            lock.unlock()
        }
        func read() -> (Int, Int) {
            lock.lock()
            defer { lock.unlock() }
            return (direct, queued)
        }
    }
    let box = Box()
    let queue = OperationQueue()
    queue.maxConcurrentOperationCount = 1
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.q3_queue_and_no_queue_other.Q")
    let t1 = center.addObserver(forName: name, object: nil, queue: queue) { _ in box.add(queued: true) }
    let t2 = center.addObserver(forName: name, object: nil, queue: nil) { _ in box.add(queued: false) }
    let t3 = center.addObserver(forName: name, object: nil, queue: queue) { _ in box.add(queued: true) }
    center.post(name: name, object: nil)
    center.post(name: name, object: nil)
    queue.waitUntilAllOperationsAreFinished()
    let (direct, queued) = box.read()
    for t in [t1, t2, t3] { center.removeObserver(t) }
    r.record("direct_calls", direct)
    r.record("queued_calls", queued)
}
