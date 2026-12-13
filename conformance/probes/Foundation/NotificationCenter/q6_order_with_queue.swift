// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_q6_order_with_queue(_ r: Recorder) {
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
    let name = Notification.Name("probe.NotificationCenter.q6_order_with_queue.A")
    let t1 = center.addObserver(forName: name, object: nil, queue: nil) { _ in box.add("1") }
    let t2 = center.addObserver(forName: name, object: nil, queue: queue) { _ in box.add("2") }
    let t3 = center.addObserver(forName: name, object: nil, queue: nil) { _ in box.add("3") }
    center.post(name: name, object: nil)
    queue.waitUntilAllOperationsAreFinished()
    r.record("log", box.read())
    center.removeObserver(t1)
    center.removeObserver(t2)
    center.removeObserver(t3)
}
