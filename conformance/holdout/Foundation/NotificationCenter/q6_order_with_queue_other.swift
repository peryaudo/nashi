// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_q6_order_with_queue_other(_ r: Recorder) {
    final class Box: @unchecked Sendable {
        let lock = NSLock()
        var items: [String] = []
        func add(_ tag: String) { lock.lock(); items.append(tag); lock.unlock() }
        func read() -> [String] { lock.lock(); defer { lock.unlock() }; return items }
    }
    let box = Box()
    let queue = OperationQueue()
    queue.maxConcurrentOperationCount = 1
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.q6_order_with_queue_other.A")
    let t1 = center.addObserver(forName: name, object: nil, queue: queue) { _ in box.add("q1") }
    let t2 = center.addObserver(forName: name, object: nil, queue: nil) { _ in box.add("d2") }
    let t3 = center.addObserver(forName: name, object: nil, queue: queue) { _ in box.add("q3") }
    let t4 = center.addObserver(forName: name, object: nil, queue: nil) { _ in box.add("d4") }
    center.post(name: name, object: nil)
    queue.waitUntilAllOperationsAreFinished()
    r.record("log", box.read())
    for t in [t1, t2, t3, t4] { center.removeObserver(t) }
}
