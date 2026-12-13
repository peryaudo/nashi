// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_q8_queue_block_removes_itself(_ r: Recorder) {
    final class Box: @unchecked Sendable {
        let lock = NSLock()
        var calls = 0
        var token: (any NSObjectProtocol)?
    }
    let box = Box()
    let queue = OperationQueue()
    queue.maxConcurrentOperationCount = 1
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.q8_queue_block_removes_itself.A")
    let token = center.addObserver(forName: name, object: nil, queue: queue) { _ in
        box.lock.lock()
        box.calls += 1
        let own = box.token
        box.lock.unlock()
        if let own { center.removeObserver(own) }
    }
    box.token = token
    var counts: [Int] = []
    for _ in 0..<3 {
        box.lock.lock()
        let before = box.calls
        box.lock.unlock()
        center.post(name: name, object: nil)
        queue.waitUntilAllOperationsAreFinished()
        box.lock.lock()
        counts.append(box.calls - before)
        box.lock.unlock()
    }
    r.record("calls_per_post", counts)
    center.removeObserver(token)
}
