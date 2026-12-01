// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_q4_remove_with_queue(_ r: Recorder) {
    final class Box: @unchecked Sendable {
        let lock = NSLock()
        var calls = 0
        func add() {
            lock.lock()
            calls += 1
            lock.unlock()
        }
        func read() -> Int {
            lock.lock()
            defer { lock.unlock() }
            return calls
        }
    }
    let box = Box()
    let queue = OperationQueue()
    queue.maxConcurrentOperationCount = 1
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.q4_remove_with_queue.A")
    let token = center.addObserver(forName: name, object: nil, queue: queue) { _ in box.add() }
    center.removeObserver(token)
    center.post(name: name, object: nil)
    queue.waitUntilAllOperationsAreFinished()
    r.record("calls", box.read())
}
